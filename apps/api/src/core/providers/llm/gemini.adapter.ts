import { Inject, Injectable, Logger } from '@nestjs/common';
import { APP_CONFIG, type AppConfig } from '../../config';
import { ProviderUnavailableError } from '../call-policy';
import {
  type LlmMessage,
  type LlmProvider,
  type LlmRequest,
  type LlmResult,
  type LlmStopReason,
  type LlmTier,
  type LlmToolCall,
} from './llm.provider';

const BASE = 'https://generativelanguage.googleapis.com/v1beta/models';

interface GeminiPart {
  text?: string;
  thought?: boolean;
  functionCall?: { id?: string; name: string; args?: unknown };
  functionResponse?: { id?: string; name: string; response: Record<string, unknown> };
  thoughtSignature?: string;
}
interface GeminiContent {
  role: 'user' | 'model';
  parts: GeminiPart[];
}
interface GeminiResponse {
  candidates?: { content?: GeminiContent; finishReason?: string }[];
  promptFeedback?: { blockReason?: string };
  usageMetadata?: { promptTokenCount?: number; candidatesTokenCount?: number };
  modelVersion?: string;
}

/** Tool call ids carry the function name, because Gemini function responses are matched by name. */
const toolId = (name: string, i: number): string => `${name}#${String(i)}`;
const toolName = (id: string): string => id.split('#')[0] ?? id;

/**
 * Google Gemini (generateContent REST API, AI Studio key): tool use via function calling,
 * structured output via responseJsonSchema, SSE streaming.
 */
/** Tried after the configured models (both available to new keys in Nov 2026). */
const FALLBACK_MODELS = ['gemini-3-flash-preview', 'gemini-3.1-flash-lite'];

/** Time allowed for a model to start answering before the next one is tried. */
const FIRST_BYTE_MS = 20_000;

class ModelUnavailableError extends Error {
  constructor(
    readonly status: number,
    detail: string,
  ) {
    super(`Gemini model unavailable (${String(status)}): ${detail}`);
  }
}

@Injectable()
export class GeminiLlmAdapter implements LlmProvider {
  readonly name = 'gemini';
  private readonly logger = new Logger(GeminiLlmAdapter.name);
  private readonly apiKey: string;
  private readonly models: Record<LlmTier, string>;

  constructor(@Inject(APP_CONFIG) config: AppConfig) {
    if (!config.ai.geminiApiKey) throw new Error('GEMINI_API_KEY is not configured');
    this.apiKey = config.ai.geminiApiKey;
    this.models = { default: config.ai.geminiModelDefault, cheap: config.ai.geminiModelCheap };
  }

  modelFor(tier: LlmTier): string {
    return this.models[tier];
  }

  /**
   * Models to try in order: the tier's model, the other tier's, then known
   * fallbacks. Google retires models for new keys and returns 503 under load,
   * so one unavailable model should not take the guide down.
   */
  private candidates(tier: LlmTier): string[] {
    const other = tier === 'default' ? this.models.cheap : this.models.default;
    return [...new Set([this.models[tier], other, ...FALLBACK_MODELS])];
  }

  /** POSTs to the first model that answers; returns the response and that model. */
  private async postAny(
    tier: LlmTier,
    action: string,
    req: LlmRequest,
  ): Promise<[Response, string]> {
    let lastError: unknown;
    for (const model of this.candidates(tier)) {
      try {
        return [await this.post(`${model}:${action}`, req), model];
      } catch (err) {
        if (!(err instanceof ModelUnavailableError)) throw err;
        this.logger.warn(
          { model, status: err.status },
          'Gemini model unavailable, trying the next one',
        );
        lastError = err;
      }
    }
    this.logger.error({ err: lastError }, 'No Gemini model available');
    throw new ProviderUnavailableError('gemini');
  }

  async complete(req: LlmRequest): Promise<LlmResult> {
    const [res, model] = await this.postAny(req.tier, 'generateContent', req);
    return this.toResult((await res.json()) as GeminiResponse, model);
  }

  async stream(req: LlmRequest, onText: (delta: string) => void): Promise<LlmResult> {
    const [res, model] = await this.postAny(req.tier, 'streamGenerateContent?alt=sse', req);
    if (!res.body) return this.complete(req);
    const parts: GeminiPart[] = [];
    let last: GeminiResponse = {};
    const decoder = new TextDecoder();
    let buf = '';
    const reader = res.body.getReader();
    for (;;) {
      const chunk = (await reader.read()) as { done: boolean; value?: Uint8Array };
      if (chunk.done) break;
      const value = chunk.value ?? new Uint8Array();
      buf += decoder.decode(value, { stream: true });
      let nl: number;
      while ((nl = buf.indexOf('\n')) >= 0) {
        const line = buf.slice(0, nl).trim();
        buf = buf.slice(nl + 1);
        if (!line.startsWith('data:')) continue;
        const data = JSON.parse(line.slice(5)) as GeminiResponse;
        last = data;
        for (const p of data.candidates?.[0]?.content?.parts ?? []) {
          if (p.text && !p.thought) onText(p.text);
          parts.push(p);
        }
      }
    }
    const cand = last.candidates?.[0];
    return this.toResult(
      {
        ...last,
        candidates: [
          {
            content: { role: 'model', parts },
            ...(cand?.finishReason ? { finishReason: cand.finishReason } : {}),
          },
        ],
      },
      model,
    );
  }

  private async post(path: string, req: LlmRequest): Promise<Response> {
    let res: Response;
    // A model that has not started answering in 20 s is overloaded: give up on
    // it so the next model is tried, instead of the pilgrim waiting two minutes.
    const firstByte = new AbortController();
    const timer = setTimeout(() => {
      firstByte.abort();
    }, FIRST_BYTE_MS);
    try {
      res = await fetch(`${BASE}/${path}`, {
        method: 'POST',
        headers: { 'content-type': 'application/json', 'x-goog-api-key': this.apiKey },
        body: JSON.stringify(this.body(req, path.split(':')[0] ?? '')),
        signal: AbortSignal.any([firstByte.signal, AbortSignal.timeout(120_000)]),
      });
    } catch (err) {
      if (firstByte.signal.aborted) throw new ModelUnavailableError(504, 'no response in time');
      this.logger.warn({ err }, 'Gemini API unreachable');
      throw new ProviderUnavailableError('gemini');
    } finally {
      clearTimeout(timer);
    }
    // 404: model retired for this key; 429 / 5xx: quota or overload.
    if (res.status === 404 || res.status === 429 || res.status >= 500) {
      throw new ModelUnavailableError(res.status, (await res.text()).slice(0, 300));
    }
    if (!res.ok) throw new Error(`Gemini API ${String(res.status)}: ${await res.text()}`);
    return res;
  }

  private body(req: LlmRequest, model = ''): Record<string, unknown> {
    // Only the Flash models think at "minimal"; Pro models take "low" instead.
    const effort = req.effort === 'minimal' && model.includes('pro') ? 'low' : req.effort;
    return {
      systemInstruction: { parts: [{ text: req.system }] },
      contents: req.messages.map(toContent),
      ...(req.tools?.length
        ? {
            tools: [
              {
                functionDeclarations: req.tools.map((t) => ({
                  name: t.name,
                  description: t.description,
                  parametersJsonSchema: { type: 'object', ...t.inputSchema },
                })),
              },
            ],
          }
        : {}),
      generationConfig: {
        maxOutputTokens: req.maxTokens ?? (req.tier === 'cheap' ? 2_000 : 16_000),
        // Gemini 3 thinks at "high" by default, which adds seconds before the
        // first token. Low is plenty for a travel guide; callers can ask for more.
        thinkingConfig: { thinkingLevel: effort ?? 'low' },
        ...(req.jsonSchema
          ? { responseMimeType: 'application/json', responseJsonSchema: req.jsonSchema }
          : {}),
      },
    };
  }

  private toResult(r: GeminiResponse, model: string): LlmResult {
    const cand = r.candidates?.[0];
    const parts = cand?.content?.parts ?? [];
    let text = '';
    const toolCalls: LlmToolCall[] = [];
    parts.forEach((p, i) => {
      if (p.text && !p.thought) text += p.text;
      if (p.functionCall)
        toolCalls.push({
          id: toolId(p.functionCall.name, i),
          name: p.functionCall.name,
          input: p.functionCall.args ?? {},
        });
    });
    const reason = cand?.finishReason;
    const refused =
      Boolean(r.promptFeedback?.blockReason) ||
      reason === 'SAFETY' ||
      reason === 'PROHIBITED_CONTENT' ||
      reason === 'BLOCKLIST';
    const stopReason: LlmStopReason = toolCalls.length
      ? 'tool_use'
      : refused
        ? 'refusal'
        : reason === 'MAX_TOKENS'
          ? 'max_tokens'
          : 'end';
    if (refused) this.logger.warn({ reason, model }, 'model declined the request');
    return {
      text,
      toolCalls,
      stopReason,
      raw: { role: 'model', parts } satisfies GeminiContent,
      model: r.modelVersion ?? model,
      usage: {
        inputTokens: r.usageMetadata?.promptTokenCount ?? 0,
        outputTokens: r.usageMetadata?.candidatesTokenCount ?? 0,
      },
    };
  }
}

function toContent(m: LlmMessage): GeminiContent {
  if (m.role === 'assistant') {
    return 'raw' in m ? (m.raw as GeminiContent) : { role: 'model', parts: [{ text: m.text }] };
  }
  if ('toolResults' in m) {
    return {
      role: 'user',
      parts: m.toolResults.map((r) => ({
        functionResponse: {
          name: toolName(r.toolCallId),
          response: r.isError ? { error: r.content } : { result: r.content },
        },
      })),
    };
  }
  return { role: 'user', parts: [{ text: m.text }] };
}

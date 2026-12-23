import { Logger } from '@nestjs/common';
import type { AppConfig } from '../../config';
import { ProviderUnavailableError } from '../call-policy';
import type { LlmMessage, LlmProvider, LlmRequest, LlmResult, LlmTier } from './llm.provider';

const API = 'https://api.elevenlabs.io/v1/convai/conversation/get-signed-url';
/** No answer started in this time: give up so the local guide can answer. */
const FIRST_TOKEN_MS = 20_000;
const TOTAL_MS = 90_000;

const NO_TOOLS = `
You have no tools in this chat. Use only the SOURCES and TEMPLE TIMINGS above for facts; never invent aarti, darshan or opening times, prices or phone numbers. If a time is not listed there, say it is not published yet and suggest the temple's page in the TirthNow app.`;

/**
 * Text chat through an ElevenLabs agent (ELEVENLABS_TEXT_AGENT_ID) in text-only
 * mode, so the guide runs on the ElevenLabs bill instead of a separate LLM key.
 * Each request opens one conversation: the system prompt goes in as an override,
 * earlier turns are folded into the prompt, and the answer streams back as
 * `agent_chat_response_part` events. Tool calls are not used.
 */
export class ElevenLabsLlmAdapter implements LlmProvider {
  readonly name = 'elevenlabs';
  private readonly logger = new Logger(ElevenLabsLlmAdapter.name);
  private readonly apiKey: string;
  private readonly agentId: string;

  constructor(config: AppConfig) {
    this.apiKey = config.ai.elevenlabs.apiKey ?? '';
    this.agentId = config.ai.elevenlabs.textAgentId ?? '';
  }

  modelFor(_tier: LlmTier): string {
    return 'elevenlabs-agent';
  }

  complete(req: LlmRequest): Promise<LlmResult> {
    return this.stream(req, () => undefined);
  }

  async stream(req: LlmRequest, onText: (delta: string) => void): Promise<LlmResult> {
    const url = await this.signedUrl();
    const { prompt, question } = toPrompt(req);
    const text = await new Promise<string>((resolve, reject) => {
      const ws = new WebSocket(url);
      let out = '';
      let streamed = false;
      let done = false;
      const finish = (err?: Error): void => {
        if (done) return;
        done = true;
        clearTimeout(firstTimer);
        clearTimeout(totalTimer);
        try {
          ws.close();
        } catch {
          // already closed
        }
        if (err && !out) reject(err);
        else resolve(out);
      };
      const firstTimer = setTimeout(() => {
        finish(new ProviderUnavailableError('elevenlabs'));
      }, FIRST_TOKEN_MS);
      const totalTimer = setTimeout(() => {
        finish(new ProviderUnavailableError('elevenlabs'));
      }, TOTAL_MS);

      ws.addEventListener('open', () => {
        ws.send(
          JSON.stringify({
            type: 'conversation_initiation_client_data',
            conversation_config_override: {
              agent: { prompt: { prompt }, first_message: '' },
              conversation: { text_only: true },
            },
          }),
        );
        ws.send(JSON.stringify({ type: 'user_message', text: question }));
      });
      ws.addEventListener('message', (ev: MessageEvent) => {
        let msg: ElMessage;
        try {
          msg = JSON.parse(String(ev.data)) as ElMessage;
        } catch {
          return;
        }
        switch (msg.type) {
          case 'ping':
            ws.send(JSON.stringify({ type: 'pong', event_id: msg.ping_event?.event_id }));
            break;
          case 'agent_chat_response_part': {
            const part = msg.text_response_part;
            clearTimeout(firstTimer);
            if (part?.type === 'delta' && part.text) {
              streamed = true;
              out += part.text;
              onText(part.text);
            } else if (part?.type === 'stop') {
              finish();
            }
            break;
          }
          case 'agent_response': {
            const full = msg.agent_response_event?.agent_response ?? '';
            clearTimeout(firstTimer);
            if (!streamed && full) {
              out = full;
              onText(full);
            }
            finish();
            break;
          }
          default:
            break;
        }
      });
      ws.addEventListener('error', () => {
        finish(new ProviderUnavailableError('elevenlabs'));
      });
      ws.addEventListener('close', () => {
        finish(new ProviderUnavailableError('elevenlabs'));
      });
    });
    const approx = (s: string): number => Math.ceil(s.length / 4);
    return {
      text: req.jsonSchema ? extractJson(text) : text,
      toolCalls: [],
      stopReason: 'end',
      raw: null,
      model: 'elevenlabs-agent',
      usage: { inputTokens: approx(prompt + question), outputTokens: approx(text) },
    };
  }

  private async signedUrl(): Promise<string> {
    try {
      const res = await fetch(`${API}?agent_id=${encodeURIComponent(this.agentId)}`, {
        headers: { 'xi-api-key': this.apiKey },
        signal: AbortSignal.timeout(8_000),
      });
      if (!res.ok) throw new Error(`signed url ${String(res.status)}`);
      const body = (await res.json()) as { signed_url?: string };
      if (!body.signed_url) throw new Error('no signed url');
      return body.signed_url;
    } catch (err) {
      this.logger.warn({ err }, 'ElevenLabs agent unreachable');
      throw new ProviderUnavailableError('elevenlabs');
    }
  }
}

interface ElMessage {
  type?: string;
  ping_event?: { event_id?: number };
  text_response_part?: { type?: 'start' | 'delta' | 'stop'; text?: string };
  agent_response_event?: { agent_response?: string };
}

function textOf(m: LlmMessage): string {
  return 'text' in m ? m.text : '';
}

/** The system prompt plus earlier turns, and the last user message on its own. */
function toPrompt(req: LlmRequest): { prompt: string; question: string } {
  const msgs = req.messages.filter((m) => textOf(m).trim());
  const last = msgs.at(-1);
  const question = last?.role === 'user' ? textOf(last) : '';
  const earlier = (question ? msgs.slice(0, -1) : msgs)
    .map((m) => `${m.role === 'user' ? 'Pilgrim' : 'Guide'}: ${textOf(m)}`)
    .join('\n');
  let prompt = req.system + (req.tools?.length ? NO_TOOLS : '');
  if (req.jsonSchema) {
    prompt += `\nReply with JSON only, matching this schema: ${JSON.stringify(req.jsonSchema)}`;
  }
  if (earlier) prompt += `\n\nConversation so far:\n${earlier}`;
  return { prompt, question: question || earlier || 'Hello' };
}

/** The first {...} block of a reply, for callers that asked for JSON. */
function extractJson(s: string): string {
  const a = s.indexOf('{');
  const b = s.lastIndexOf('}');
  return a >= 0 && b > a ? s.slice(a, b + 1) : s;
}

import { createHash } from 'node:crypto';
import { Inject, Injectable, Logger } from '@nestjs/common';
import { type ChatMessage, type ChatSession, type Prisma } from '@prisma/client';
import { type AiCitation, ERROR_CODES, type Lang } from '@tirth-now/shared-types';
import { type AuthPrincipal } from '../../../core/auth';
import { APP_CONFIG, type AppConfig } from '../../../core/config';
import { CacheService } from '../../../core/cache';
import { AppException, afterCursor, NEWEST_FIRST, pageSize, toPage } from '../../../core/http';
import { PrismaService } from '../../../core/prisma';
import {
  LLM_PROVIDER,
  type LlmMessage,
  type LlmProvider,
  MODERATION_PROVIDER,
  type ModerationProvider,
} from '../../../core/providers';
import { addDays, istDate } from '../../../core/time';
import { CatalogFacade } from '../../catalog';
import { type CreateChatSessionDto, type ReplyLang } from '../dto/ai.dto';
import { AI_TOOLS, AiToolsService } from './ai-tools';
import { KnowledgeService, type RetrievedChunk } from './knowledge.service';
import { localAnswer, localSources } from './local-guide';
import { QuotaService } from './quota.service';

const HISTORY_TURNS = 10;
const MAX_TOOL_ROUNDS = 4;
const SUMMARIZE_AFTER = 16;

export type ChatEmit = (event: 'token' | 'citation' | 'done' | 'error', data: object) => void;

interface Prepared {
  session: ChatSession;
  userMessage: ChatMessage;
  lang: Lang;
  replyLang?: ReplyLang;
}

const LANG_NAMES: Record<ReplyLang, string> = {
  en: 'English',
  hi: 'Hindi',
  mr: 'Marathi',
  gu: 'Gujarati',
  bn: 'Bengali',
  pa: 'Punjabi',
  ta: 'Tamil',
  te: 'Telugu',
  kn: 'Kannada',
  ml: 'Malayalam',
  or: 'Odia',
};

const REFUSAL: Record<Lang, string> = {
  en: 'I can help with temples, aarti times, festivals, parikrama, travel and safety in Braj. Could you ask me something about your yatra?',
  hi: 'मैं ब्रज के मंदिरों, आरती के समय, त्योहारों, परिक्रमा, यात्रा और सुरक्षा के बारे में मदद कर सकता हूँ। अपनी यात्रा से जुड़ा कुछ पूछिए।',
};
const UNSAFE: Record<Lang, string> = {
  en: 'Sorry, I could not answer that properly. Please try asking in a different way.',
  hi: 'क्षमा करें, मैं इसका सही उत्तर नहीं दे सका। कृपया दूसरे तरीके से पूछें।',
};

const CLASSIFY_SCHEMA = {
  type: 'object',
  properties: { onTopic: { type: 'boolean' }, reason: { type: 'string' } },
  required: ['onTopic', 'reason'],
  additionalProperties: false,
};

const CLASSIFY_SYSTEM = `[task:classify]
Decide whether a message to a pilgrimage travel guide for India (temples and tirthas across the country, with detailed data for Braj: Mathura, Vrindavan, Govardhan, Barsana, Nandgaon, Gokul) is on topic.
On topic: temples, deities and their stories, aarti/darshan, festivals, rituals and etiquette, parikrama, food, stays, transport, weather, shopping, safety, and greetings or follow-ups in an ongoing chat.
Off topic: anything unrelated (coding, finance, politics, homework, general trivia). Reply with JSON only.`;

/** Normalised first-question cache key (answers that used tools are never cached: times change daily). */
const cacheKey = (text: string, cityId: string | null, lang: Lang) =>
  `ai-answer:${createHash('sha256')
    .update(
      `${text
        .toLowerCase()
        .replace(/[^\p{L}\p{M}\p{N}]+/gu, ' ')
        .trim()}|${cityId ?? ''}|${lang}`,
    )
    .digest('hex')}`;

interface CachedAnswer {
  text: string;
  citations: AiCitation[];
}

const KNOWLEDGE_DEADLINE_MS = 1_500;

/** Resolves with [fallback] if [p] fails or takes longer than [ms]. */
function withDeadline<T>(p: Promise<T>, ms: number, fallback: T): Promise<T> {
  return new Promise((resolve) => {
    const t = setTimeout(() => {
      resolve(fallback);
    }, ms);
    p.then(
      (v) => {
        clearTimeout(t);
        resolve(v);
      },
      () => {
        clearTimeout(t);
        resolve(fallback);
      },
    );
  });
}

// Timing answers change every day, so they are never served from the answer cache.
const TIMING_RE =
  /aart?i|darshan|timing|time|open|close|khul|band|samay|baje|कब|समय|आरती|दर्शन|खुल|बंद|बजे/i;
const NAME_STOP = new Set(['shri', 'sri', 'temple', 'mandir', 'the', 'ji', 'श्री', 'मंदिर', 'जी']);

function norm(s: string): string {
  return s
    .toLowerCase()
    .replace(/[^\p{L}\p{M}\p{N}]+/gu, ' ')
    .trim();
}

/** Opening hours JSON ({ daily: [["07:00","12:00"], ...], note }) as one line. */
function hoursText(h: unknown): string {
  if (!h || typeof h !== 'object') return 'not published.';
  const o = h as { daily?: unknown; note?: unknown };
  const parts: string[] = [];
  if (Array.isArray(o.daily)) {
    const ranges = o.daily
      .filter((r): r is [string, string] => Array.isArray(r) && r.length === 2)
      .map(([a, b]) => `${a}–${b}`);
    if (ranges.length) parts.push(`${ranges.join(', ')} IST daily`);
  }
  if (typeof o.note === 'string' && o.note) parts.push(o.note);
  return parts.length ? parts.join('. ') : 'not published.';
}

@Injectable()
export class ChatService {
  private readonly logger = new Logger(ChatService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly knowledge: KnowledgeService,
    private readonly tools: AiToolsService,
    private readonly quota: QuotaService,
    private readonly catalog: CatalogFacade,
    private readonly cache: CacheService,
    @Inject(LLM_PROVIDER) private readonly llm: LlmProvider,
    @Inject(MODERATION_PROVIDER) private readonly moderation: ModerationProvider,
    @Inject(APP_CONFIG) private readonly config: AppConfig,
  ) {}

  // ───────────── sessions ─────────────

  async createSession(user: AuthPrincipal, dto: CreateChatSessionDto, lang: Lang) {
    const cityId = dto.city ? await this.catalog.cityIdBySlug(dto.city) : undefined;
    const s = await this.prisma.chatSession.create({
      data: { userId: user.userId, lang: dto.lang ?? lang, cityId: cityId ?? null },
    });
    return sessionResponse(s);
  }

  async listSessions(user: AuthPrincipal, q: { cursor?: string; limit?: number }) {
    const limit = pageSize(q.limit);
    const rows = await this.prisma.chatSession.findMany({
      where: { userId: user.userId, ...afterCursor(q.cursor) },
      orderBy: NEWEST_FIRST,
      take: limit + 1,
    });
    return toPage(rows, limit, sessionResponse);
  }

  async getSession(user: AuthPrincipal, id: string) {
    const s = await this.owned(user, id);
    const messages = await this.prisma.chatMessage.findMany({
      where: { sessionId: id, role: { in: ['user', 'assistant'] } },
      orderBy: { createdAt: 'asc' },
      take: 200,
    });
    return { ...sessionResponse(s), messages: messages.map(messageResponse) };
  }

  async deleteSession(user: AuthPrincipal, id: string): Promise<void> {
    await this.owned(user, id);
    await this.prisma.chatSession.delete({ where: { id } });
  }

  // ───────────── a turn ─────────────

  /** Checks that must fail as normal HTTP errors, before the SSE stream opens. */
  async prepare(
    user: AuthPrincipal,
    sessionId: string,
    content: string,
    replyLang?: ReplyLang,
  ): Promise<Prepared> {
    const session = await this.owned(user, sessionId);
    await this.quota.consume(user);
    const userMessage = await this.prisma.chatMessage.create({
      data: { sessionId, role: 'user', content: content.trim() },
    });
    const lang: Lang = session.lang === 'hi' ? 'hi' : 'en';
    return { session, userMessage, lang, replyLang: replyLang === lang ? undefined : replyLang };
  }

  async run(user: AuthPrincipal, p: Prepared, emit: ChatEmit): Promise<void> {
    const started = Date.now();
    const question = p.userMessage.content;
    let inputTokens = 0;
    let outputTokens = 0;
    try {
      // The topic check runs alongside the answer: tokens are held back until
      // it says the question is on topic, so the answer is not delayed by it.
      const verdictP = this.llm.complete({
        tier: 'cheap',
        system: CLASSIFY_SYSTEM,
        messages: [{ role: 'user', text: question }],
        jsonSchema: CLASSIFY_SCHEMA,
        maxTokens: 200,
        effort: 'low',
      });
      const g: { gate: 'pending' | 'on' | 'off' } = { gate: 'pending' };
      const held: string[] = [];
      const gated = verdictP.then((v) => {
        inputTokens += v.usage.inputTokens;
        outputTokens += v.usage.outputTokens;
        g.gate = this.onTopic(v.text) ? 'on' : 'off';
        if (g.gate === 'on') for (const t of held.splice(0)) emit('token', { text: t });
        return v;
      });
      // Swallow here; the rejection is rethrown where `gated` is awaited.
      gated.catch(() => undefined);
      const refuse = async (): Promise<void> => {
        const verdict = await gated;
        await this.finish(
          user,
          p,
          {
            text: REFUSAL[p.lang],
            citations: [],
            toolCalls: [],
            model: verdict.model,
            inputTokens,
            outputTokens,
            started,
            flagged: false,
          },
          emit,
          true,
        );
      };
      const [sources, history, priorCount] = await Promise.all([
        // The knowledge search (embeddings + vector query) gets 1.5 s; after that
        // the answer starts with the offline guide's sources alone.
        withDeadline(
          this.knowledge.search(question, { cityId: p.session.cityId }),
          KNOWLEDGE_DEADLINE_MS,
          [],
        ).then((found) => [...localSources(question), ...found].slice(0, 8)),
        this.history(p.session.id, p.userMessage.id),
        this.prisma.chatMessage.count({
          where: { sessionId: p.session.id, id: { not: p.userMessage.id } },
        }),
      ]);

      const key = cacheKey(question, p.session.cityId, p.lang) + (p.replyLang ?? '');
      if (
        priorCount === 0 &&
        !TIMING_RE.test(question) &&
        this.config.ai.responseCacheSeconds > 0
      ) {
        const hit = await this.cache.get<CachedAnswer>(key);
        if (hit) {
          await gated;
          if (g.gate === 'off') {
            await refuse();
            return;
          }
          for (const word of hit.text.match(/\S+\s*/g) ?? []) emit('token', { text: word });
          await this.finish(
            user,
            p,
            {
              text: hit.text,
              citations: hit.citations,
              toolCalls: [],
              model: 'cache',
              inputTokens: 0,
              outputTokens: 0,
              started,
              flagged: false,
            },
            emit,
            false,
          );
          return;
        }
      }

      const system =
        (await this.systemPrompt(p.session, p.lang, sources, p.replyLang)) +
        (await this.templeTimings(question, p.lang));
      const messages: LlmMessage[] = [...history, { role: 'user', text: question }];
      const toolLog: { name: string; input: unknown; output: string }[] = [];
      let text = '';
      let model = '';
      let usedLocal = false;
      try {
        for (let round = 0; round <= MAX_TOOL_ROUNDS; round++) {
          const res = await this.llm.stream(
            {
              tier: 'default',
              system,
              messages,
              tools: round < MAX_TOOL_ROUNDS ? AI_TOOLS : [],
              // Short spoken answers: little thinking, so the first words come quickly.
              maxTokens: 1_500,
              effort: 'minimal',
            },
            (delta) => {
              if (g.gate === 'on') emit('token', { text: delta });
              else if (g.gate === 'pending') held.push(delta);
            },
          );
          inputTokens += res.usage.inputTokens;
          outputTokens += res.usage.outputTokens;
          model = res.model;
          text += res.text;
          if (g.gate === 'off') break;
          if (res.stopReason !== 'tool_use' || res.toolCalls.length === 0) {
            if (res.stopReason === 'refusal' && !text.trim()) text = UNSAFE[p.lang];
            break;
          }
          const results = await Promise.all(res.toolCalls.map((c) => this.tools.run(c, p.lang)));
          res.toolCalls.forEach((c, i) =>
            toolLog.push({ name: c.name, input: c.input, output: results[i]?.content ?? '' }),
          );
          messages.push(
            { role: 'assistant', raw: res.raw },
            { role: 'user', toolResults: results },
          );
        }
      } catch (err) {
        // The AI provider is down or has no key: answer from the offline India temple guide.
        const local = text.trim() ? null : localAnswer(question, p.lang);
        if (!local) throw err;
        this.logger.warn({ err, sessionId: p.session.id }, 'llm failed, answered from local guide');
        usedLocal = true;
        text = local;
        model = 'local-guide';
        g.gate = 'on';
        held.length = 0;
        for (const word of local.match(/\S+\s*/g) ?? []) emit('token', { text: word });
      }

      if (!usedLocal) await gated;
      if (g.gate === 'off') {
        await refuse();
        return;
      }
      const check = await this.moderation.moderateText(text);
      const flagged = check.flagged;
      if (flagged) text = UNSAFE[p.lang];
      const citations = flagged ? [] : citationsIn(text, sources);
      const answer = {
        text,
        citations,
        toolCalls: toolLog,
        model,
        inputTokens,
        outputTokens,
        started,
        flagged,
      };
      await this.finish(user, p, answer, emit, false);
      if (
        priorCount === 0 &&
        !TIMING_RE.test(question) &&
        toolLog.length === 0 &&
        !flagged &&
        this.config.ai.responseCacheSeconds > 0
      ) {
        await this.cache.set(
          key,
          { text, citations } satisfies CachedAnswer,
          this.config.ai.responseCacheSeconds,
        );
      }
      if (priorCount + 2 >= SUMMARIZE_AFTER && (priorCount + 2) % 8 === 0)
        await this.summarize(p.session.id);
    } catch (err) {
      this.logger.error({ err, sessionId: p.session.id }, 'chat turn failed');
      const code = err instanceof AppException ? err.code : ERROR_CODES.PROVIDER_UNAVAILABLE;
      emit('error', {
        code,
        message: 'The guide is unavailable right now. Please try again shortly.',
      });
    }
  }

  private onTopic(json: string): boolean {
    try {
      return (JSON.parse(json) as { onTopic?: unknown }).onTopic !== false;
    } catch {
      return true; // a classifier hiccup must not block travellers
    }
  }

  private async finish(
    user: AuthPrincipal,
    p: Prepared,
    a: {
      text: string;
      citations: AiCitation[];
      toolCalls: unknown[];
      model: string;
      inputTokens: number;
      outputTokens: number;
      started: number;
      flagged: boolean;
    },
    emit: ChatEmit,
    streamText: boolean,
  ): Promise<void> {
    if (streamText) for (const word of a.text.match(/\S+\s*/g) ?? []) emit('token', { text: word });
    for (const c of a.citations) emit('citation', c);
    const saved = await this.prisma.chatMessage.create({
      data: {
        sessionId: p.session.id,
        role: 'assistant',
        content: a.text,
        citations: a.citations as unknown as Prisma.InputJsonArray,
        ...(a.toolCalls.length ? { toolCalls: a.toolCalls as Prisma.InputJsonArray } : {}),
        model: a.model,
        inputTokens: a.inputTokens,
        outputTokens: a.outputTokens,
        latencyMs: Date.now() - a.started,
        flagged: a.flagged,
      },
    });
    await this.prisma.chatSession.update({
      where: { id: p.session.id },
      data: {
        lastMessageAt: new Date(),
        ...(p.session.title ? {} : { title: p.userMessage.content.slice(0, 80) }),
      },
    });
    await this.quota.record(user.userId, {
      inputTokens: a.inputTokens,
      outputTokens: a.outputTokens,
    });
    const status = await this.quota.status(user);
    emit('done', {
      messageId: saved.id,
      userMessageId: p.userMessage.id,
      model: a.model,
      remainingQuota: status.remaining,
    });
  }

  private async systemPrompt(
    session: ChatSession,
    lang: Lang,
    sources: RetrievedChunk[],
    replyLang?: ReplyLang,
  ): Promise<string> {
    const city = session.cityId
      ? (await this.catalog.citySlugs()).find((c) => c.id === session.cityId)
      : undefined;
    const temples = (await this.catalog.temples(city ? { city: city.slug } : {}, lang)).slice(
      0,
      40,
    );
    const parts = [
      `[task:chat]
You are the Tirth Now guide for pilgrims and travellers visiting temples and tirthas across India, with the most detailed knowledge of Braj: Mathura, Vrindavan, Govardhan, Barsana, Nandgaon and Gokul. For routes, say how to reach by air, train and road from the SOURCES.
Answer in ${replyLang ? `${LANG_NAMES[replyLang]}, in its own script, whatever language the question is in` : lang === 'hi' ? 'Hindi (Devanagari), or Hinglish if the traveller writes in Hinglish' : 'English, switching to Hindi if the traveller writes in Hindi'}. Talk like a friendly, knowledgeable companion in a natural conversation: warm, direct and practical. Start with the answer in the first sentence, then add only what helps. Use short, natural sentences that sound good read aloud; avoid headings, tables and long lists unless asked. Keep most replies to 2-5 sentences, and offer one short follow-up when useful. Remember what was said earlier in the conversation.

Aarti and darshan times: state only times returned by get_aarti_schedule or listed under TEMPLE TIMINGS FROM THE TEMPLE CALENDAR, for the specific temple and date. When TEMPLE TIMINGS are given, answer with them directly. If it returns nothing, say the time is not published and suggest checking with the temple. Never estimate or recall times from memory; they change by season and festival.
Facts about temples, stories and customs: use the SOURCES below and cite them inline as [n]. If the sources do not cover a question, say so briefly rather than guessing.
For weather questions use get_weather. In an emergency, tell the traveller to press SOS in the app or call 112.
Today is ${istDate(new Date())} (IST).${city ? ` The traveller is in or planning ${city.name}.` : ''}`,
      `KNOWN TEMPLES:\n${temples.map((t) => `- ${t.name} (id: ${t.id})`).join('\n')}`,
    ];
    if (session.memorySummary)
      parts.push(`EARLIER IN THIS CONVERSATION:\n${session.memorySummary}`);
    parts.push(
      sources.length
        ? `SOURCES:\n${sources.map((s, i) => `[${String(i + 1)}] ${s.title}\n${s.content}`).join('\n\n')}`
        : 'SOURCES: none found for this question.',
    );
    return parts.join('\n\n');
  }

  /**
   * When the question asks about timings, the matching temples' aarti times
   * (today, or tomorrow if asked) and opening hours come straight from the
   * database, so the guide can answer even when the model cannot call tools.
   */
  private async templeTimings(question: string, lang: Lang): Promise<string> {
    if (!TIMING_RE.test(question)) return '';
    try {
      const [en, hi] = await Promise.all([
        this.catalog.temples({}, 'en'),
        this.catalog.temples({}, 'hi'),
      ]);
      const q = norm(question);
      const scored = en
        .map((t) => {
          const names = [t.name, hi.find((h) => h.id === t.id)?.name ?? ''];
          let best = 0;
          for (const n of names) {
            const words = norm(n)
              .split(' ')
              .filter((w) => w.length >= 3 && !NAME_STOP.has(w));
            if (!words.length) continue;
            const hit = words.filter((w) => q.includes(w)).length / words.length;
            best = Math.max(best, hit);
          }
          return { t, best };
        })
        .filter((x) => x.best >= 0.5)
        .sort((a, b) => b.best - a.best)
        .slice(0, 2);
      if (!scored.length) return '';
      const today = istDate(new Date());
      const day = /\b(kal|tomorrow)\b|कल/i.test(question) ? addDays(today, 1) : today;
      const blocks = await Promise.all(
        scored.map(async ({ t }) => {
          const [aarti, hours] = await Promise.all([
            this.catalog.aartiInstances([t.id], day, day, lang),
            this.catalog.templeHours(t.id),
          ]);
          const lines = aarti.map(
            (a) => `  ${a.name}: ${a.localTime} IST${a.isLiveStreamed ? ' (live-streamed)' : ''}`,
          );
          return [
            `${t.name} (${day}):`,
            lines.length ? `  Aarti:\n${lines.join('\n')}` : '  Aarti: not published for this day.',
            `  Opening hours: ${hoursText(hours)}`,
          ].join('\n');
        }),
      );
      return `\n\nTEMPLE TIMINGS FROM THE TEMPLE CALENDAR (authoritative; times change by season and festival):\n${blocks.join('\n')}`;
    } catch (err) {
      this.logger.warn({ err }, 'temple timings lookup failed');
      return '';
    }
  }

  private async history(sessionId: string, excludeId: string): Promise<LlmMessage[]> {
    const rows = await this.prisma.chatMessage.findMany({
      where: {
        sessionId,
        id: { not: excludeId },
        role: { in: ['user', 'assistant'] },
        flagged: false,
      },
      orderBy: { createdAt: 'desc' },
      take: HISTORY_TURNS,
    });
    const msgs = rows
      .reverse()
      .map((m): LlmMessage =>
        m.role === 'user'
          ? { role: 'user', text: m.content }
          : { role: 'assistant', text: m.content },
      );
    // The conversation must start with a user turn.
    while (msgs[0]?.role === 'assistant') msgs.shift();
    return msgs;
  }

  /** Long chats keep a rolling summary so context stays small (cheap model). */
  private async summarize(sessionId: string): Promise<void> {
    try {
      const rows = await this.prisma.chatMessage.findMany({
        where: { sessionId, role: { in: ['user', 'assistant'] } },
        orderBy: { createdAt: 'asc' },
        take: 60,
      });
      const transcript = rows
        .map((m) => `${m.role}: ${m.content}`)
        .join('\n')
        .slice(-12_000);
      const r = await this.llm.complete({
        tier: 'cheap',
        system:
          '[task:summarize]\nSummarise this pilgrimage-planning chat in under 120 words: who is travelling, dates, places, preferences and open questions. Plain text.',
        messages: [{ role: 'user', text: transcript }],
        maxTokens: 400,
        effort: 'low',
      });
      await this.prisma.chatSession.update({
        where: { id: sessionId },
        data: { memorySummary: r.text.slice(0, 2_000) },
      });
    } catch (err) {
      this.logger.warn({ err, sessionId }, 'chat summary failed');
    }
  }

  private async owned(user: AuthPrincipal, id: string): Promise<ChatSession> {
    const s = await this.prisma.chatSession.findFirst({ where: { id, userId: user.userId } });
    if (!s) throw AppException.notFound('Chat not found');
    return s;
  }
}

/** [n] markers the answer actually uses → source documents. */
export function citationsIn(text: string, sources: RetrievedChunk[]): AiCitation[] {
  const used = new Set([...text.matchAll(/\[(\d{1,2})\]/g)].map((m) => Number(m[1])));
  return [...used]
    .sort((a, b) => a - b)
    .flatMap((n) => {
      const s = sources[n - 1];
      return s ? [{ n, documentId: s.documentId, title: s.title, sourceRef: s.sourceRef }] : [];
    });
}

function sessionResponse(s: ChatSession) {
  return {
    id: s.id,
    title: s.title,
    lang: s.lang,
    cityId: s.cityId,
    lastMessageAt: s.lastMessageAt?.toISOString() ?? null,
    createdAt: s.createdAt.toISOString(),
  };
}

function messageResponse(m: ChatMessage) {
  return {
    id: m.id,
    role: m.role,
    content: m.content,
    citations: m.citations ?? [],
    createdAt: m.createdAt.toISOString(),
  };
}

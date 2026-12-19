import { INDIA_TEMPLES, type IndiaTemple } from '../data/india-temples';
import { UP_TEMPLES } from '../data/up-temples';

const ALL_TEMPLES: IndiaTemple[] = [...INDIA_TEMPLES, ...UP_TEMPLES];
import { type RetrievedChunk } from './knowledge.service';

/** What the traveller wants to know about a temple. */
export type LocalIntent = 'reach' | 'season' | 'about';

const REACH =
  /\b(reach|route|routes|how (do|can|to) (i )?(go|get)|get there|travel to|train|flight|airport|railway|station|bus|road|distance|kaise (jaye|jayen|jaaye|jaayein|pahunche|pahunchen|pahuche)|raasta|rasta|rashta|kitni door|kitna door|kahan se)\b|रास्ता|कैसे पहुं|कैसे जाएं|कैसे जाये|स्टेशन|हवाई अड्डा|ट्रेन/i;
const SEASON =
  /\b(best time|when (to|should) (i )?(visit|go)|season|month|weather|open|closing|kapat|kab (jaye|jayen|jaana|jana|khulta|khulte)|mausam)\b|कब जाएं|कब जाना|मौसम|कपाट/i;

const STOP = new Set([
  'the',
  'temple',
  'mandir',
  'mandi',
  'ji',
  'shri',
  'sri',
  'ka',
  'ki',
  'ke',
  'of',
  'about',
  'tell',
  'me',
  'what',
  'where',
  'is',
  'how',
  'to',
  'in',
  'and',
  'a',
  'for',
  'hai',
  'hain',
  'kya',
  'batao',
  'bataiye',
  'dham',
  'go',
  'visit',
  'reach',
  'mein',
  'se',
  'kaise',
  'kab',
  'i',
  'do',
  'can',
  'please',
]);

/** Words too common to identify a temple on their own ("ghat", "yamuna", "temple"). */
const GENERIC = new Set([
  'ghat',
  'ghats',
  'yamuna',
  'ganga',
  'river',
  'temple',
  'temples',
  'mandir',
  'lord',
  'goddess',
  'shri',
  'sri',
  'uttar',
  'pradesh',
  'india',
]);

const norm = (s: string) =>
  s
    .toLowerCase()
    .normalize('NFKD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/[^\p{L}\p{N}]+/gu, ' ')
    .trim();

export function intentOf(question: string): LocalIntent {
  if (REACH.test(question)) return 'reach';
  if (SEASON.test(question)) return 'season';
  return 'about';
}

/** Temples the question names, best match first (names and aliases, then place). */
export function findLocalTemples(question: string, limit = 3): IndiaTemple[] {
  const q = ` ${norm(question)} `;
  const words = q.split(' ').filter((w) => w.length > 2 && !STOP.has(w) && !GENERIC.has(w));
  const scored = ALL_TEMPLES.map((t) => {
    let score = 0;
    for (const a of t.aliases)
      if (q.includes(` ${norm(a)} `)) score = Math.max(score, 10 + a.length);
    const hay = norm(`${t.name} ${t.place} ${t.state} ${t.deity} ${t.tags.join(' ')}`).split(' ');
    for (const w of words) if (hay.includes(w)) score += 2;
    return { t, score };
  })
    .filter((x) => x.score >= 4)
    .sort((a, b) => b.score - a.score);
  return scored.slice(0, limit).map((x) => x.t);
}

/** Plain, speakable text for one temple, focused on what was asked. */
export function templeText(t: IndiaTemple, intent: LocalIntent): string {
  const where = `${t.name} is in ${t.place}, ${t.state}, and is dedicated to ${t.deity}.`;
  const reach = `To get there by air: ${t.reach.air} By train: ${t.reach.rail} By road: ${t.reach.road}`;
  const season = `Best time to visit: ${t.bestTime}`;
  switch (intent) {
    case 'reach':
      return [where, reach, t.tips].filter(Boolean).join(' ');
    case 'season':
      return [where, season, t.tips].filter(Boolean).join(' ');
    default:
      return [
        t.about,
        `It is in ${t.place}, ${t.state}.`,
        `Nearest railway station: ${t.reach.rail}`,
        season,
      ]
        .filter(Boolean)
        .join(' ');
  }
}

/** The local guide as knowledge sources, so real models and the offline answer use the same facts. */
export function localSources(question: string): RetrievedChunk[] {
  const intent = intentOf(question);
  return findLocalTemples(question).map((t) => ({
    id: `local:${norm(t.name).replace(/ /g, '-')}`,
    documentId: 'local:india-temples',
    title: t.name,
    sourceRef: 'local:india-temples',
    content: templeText(t, intent),
    score: 1,
  }));
}

/** An answer without any model: used offline (mock) and when the AI provider is down. */
export function localAnswer(question: string, lang: 'en' | 'hi'): string | null {
  const [first, second] = findLocalTemples(question, 2);
  if (!first) return null;
  const intent = intentOf(question);
  const parts = [`Radhe Radhe! ${templeText(first, intent)}`];
  if (second && second.name !== first.name)
    parts.push(`You may also like ${second.name} in ${second.place}, ${second.state}.`);
  parts.push(
    lang === 'hi'
      ? 'आरती और दर्शन का समय मौसम के साथ बदलता है, कृपया मंदिर से पुष्टि करें।'
      : 'Aarti and darshan times change with the season, so please confirm them with the temple.',
  );
  return parts.join(' ');
}

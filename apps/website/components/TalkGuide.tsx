'use client';

import { createElement, useEffect, useState } from 'react';
import { type Lang } from '@/lib/content';
import { APK_URL } from '@/lib/download';
import { Reveal } from '@/components/motion';

/**
 * Public ElevenLabs agent id of the TirthNow Guide (not a secret: the widget needs it in the
 * page). Override with NEXT_PUBLIC_ELEVENLABS_AGENT_ID; empty hides the section and widget.
 */
export const AGENT_ID =
  process.env.NEXT_PUBLIC_ELEVENLABS_AGENT_ID ?? 'agent_1601m9j73pwnev2rgr4bqwbhr9pa';
/** Public agent id of AI Pandit Ji (puja, path, jyotish, palmistry). */
export const PANDIT_AGENT_ID =
  process.env.NEXT_PUBLIC_ELEVENLABS_PANDIT_AGENT_ID ?? 'agent_7501mabrq9z6eatts0ysaa6k2b7h';
const WIDGET_SRC = 'https://unpkg.com/@elevenlabs/convai-widget-embed@0.30.0/dist/index.js';

const TEXT = {
  en: {
    kicker: 'Live AI voice guide',
    title: 'Talk to the TirthNow Guide',
    sub: 'Ask about any temple in India: how to reach, best time, history, festivals and what to keep in mind. She answers in Hindi, English or Tamil, right here in your browser.',
    talk: 'Talk live now',
    app: 'Download the app',
    tries: ['How do I reach Banke Bihari?', 'Best time for Kedarnath?', 'Govardhan parikrama kitni lambi hai?'],
    note: 'Uses your microphone. Exact aarti times are in the app.',
    tabGuide: 'Tirth Guide',
    tabPandit: 'AI Pandit Ji',
    pandit: {
      kicker: 'AI Pandit Ji · voice',
      title: 'Ask AI Pandit Ji',
      sub: 'Puja vidhi, path, jyotish and kundli, palmistry, and which seva suits your wish. Pandit Ji answers like a family priest, in Hindi or English.',
      tries: ['Satyanarayan katha ki vidhi kya hai?', 'Shani dosh ke liye kya karein?', 'Which seva for a new home?'],
      note: 'Uses your microphone. Guidance only; book muhurat and seva in the app.',
    },
  },
  hi: {
    kicker: 'लाइव AI वॉइस गाइड',
    title: 'तीर्थनाउ गाइड से बात करें',
    sub: 'भारत के किसी भी मंदिर के बारे में पूछिए: कैसे पहुँचें, कब जाएँ, इतिहास, त्योहार और ज़रूरी बातें। हिंदी, अंग्रेज़ी या तमिल में, सीधे आपके ब्राउज़र में।',
    talk: 'अभी बात करें',
    app: 'ऐप डाउनलोड करें',
    tries: ['बांके बिहारी कैसे पहुँचें?', 'केदारनाथ कब जाएँ?', 'गोवर्धन परिक्रमा कितनी लंबी है?'],
    note: 'माइक्रोफ़ोन चाहिए। आरती का सही समय ऐप में मिलेगा।',
    tabGuide: 'तीर्थ गाइड',
    tabPandit: 'AI पंडित जी',
    pandit: {
      kicker: 'AI पंडित जी · आवाज़',
      title: 'AI पंडित जी से पूछिए',
      sub: 'पूजा विधि, पाठ, ज्योतिष और कुंडली, हस्तरेखा, और आपकी मनोकामना के लिए कौन-सी सेवा। पंडित जी कुल-पुरोहित की तरह हिंदी या अंग्रेज़ी में बताते हैं।',
      tries: ['सत्यनारायण कथा की विधि क्या है?', 'शनि दोष के लिए क्या करें?', 'गृह प्रवेश में कौन-सी पूजा?'],
      note: 'माइक्रोफ़ोन चाहिए। केवल मार्गदर्शन; मुहूर्त और सेवा ऐप में बुक करें।',
    },
  },
} as const;

/** Loads the ElevenLabs widget script once and opens the floating guide. */
function openGuide() {
  const el = document.querySelector('elevenlabs-convai');
  const btn = el?.shadowRoot?.querySelector<HTMLButtonElement>('button');
  if (btn) btn.click();
  else el?.scrollIntoView({ behavior: 'smooth' });
}

export function TalkGuide({ lang }: { lang: Lang }) {
  const base = TEXT[lang];
  const [tab, setTab] = useState<'guide' | 'pandit'>('guide');
  const pandit = tab === 'pandit' && Boolean(PANDIT_AGENT_ID);
  const t = pandit ? { ...base, ...base.pandit } : base;
  const agentId = pandit ? PANDIT_AGENT_ID : AGENT_ID;
  useEffect(() => {
    if (!AGENT_ID || document.querySelector(`script[src="${WIDGET_SRC}"]`)) return;
    const s = document.createElement('script');
    s.src = WIDGET_SRC;
    s.async = true;
    s.type = 'text/javascript';
    document.body.appendChild(s);
  }, []);
  if (!AGENT_ID) return null;
  return (
    <section className="talk-guide" id="talk">
      <div className="talk-card">
        <Reveal>
          <div className="talk-orb" aria-hidden>
            <span />
            <span />
            <span />
            <img src="/logo.png" alt="" width={84} height={84} />
          </div>
        </Reveal>
        <div className="talk-body">
          {PANDIT_AGENT_ID ? (
            <div className="talk-tabs" role="tablist">
              {(['guide', 'pandit'] as const).map((k) => (
                <button
                  key={k}
                  type="button"
                  role="tab"
                  aria-selected={tab === k}
                  className={tab === k ? 'on' : ''}
                  onClick={() => setTab(k)}
                >
                  {k === 'guide' ? base.tabGuide : `🙏 ${base.tabPandit}`}
                </button>
              ))}
            </div>
          ) : null}
          <p className="talk-kicker">{t.kicker}</p>
          <h2>{t.title}</h2>
          <p className="talk-sub">{t.sub}</p>
          <ul className="talk-tries">
            {t.tries.map((q) => (
              <li key={q}>“{q}”</li>
            ))}
          </ul>
          <div className="talk-actions">
            <button type="button" className="btn talk-btn" onClick={openGuide}>
              <span className="talk-dot" aria-hidden /> {t.talk}
            </button>
            <a className="btn ghost light" href={APK_URL}>
              ⬇ {t.app}
            </a>
          </div>
          <p className="talk-note">{t.note}</p>
        </div>
      </div>
      {createElement('elevenlabs-convai', { key: agentId, 'agent-id': agentId })}
    </section>
  );
}

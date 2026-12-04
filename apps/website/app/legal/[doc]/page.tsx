import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
import { LEGAL_DOCS, LEGAL_UPDATED } from '@/lib/legal';

export function generateStaticParams() {
  return Object.keys(LEGAL_DOCS).map((doc) => ({ doc }));
}

export function generateMetadata({ params }: { params: { doc: string } }): Metadata {
  const d = LEGAL_DOCS[params.doc];
  return { title: d ? `${d.title} — Tirth Now` : 'Tirth Now' };
}

const LINKS: [string, string][] = [
  ['privacy', 'Privacy'],
  ['terms', 'Terms'],
  ['refund', 'Refunds'],
  ['grievance', 'Grievance'],
  ['deletion', 'Delete account'],
];

export default function LegalPage({ params }: { params: { doc: string } }) {
  const d = LEGAL_DOCS[params.doc];
  if (!d) notFound();
  return (
    <main style={{ maxWidth: 780, margin: '0 auto', padding: '48px 20px 80px', lineHeight: 1.65 }}>
      <nav style={{ display: 'flex', flexWrap: 'wrap', gap: 14, marginBottom: 28, fontSize: 14 }}>
        <a href="../../">Tirth Now</a>
        {LINKS.map(([k, label]) => (
          <a key={k} href={`../${k}/`} style={{ fontWeight: k === params.doc ? 700 : 400 }}>
            {label}
          </a>
        ))}
      </nav>
      <h1 style={{ marginBottom: 4 }}>{d.title}</h1>
      <p style={{ opacity: 0.7, marginTop: 0 }}>Last updated: {LEGAL_UPDATED}</p>
      <p>{d.intro}</p>
      {d.sections.map((s) => (
        <section key={s.h}>
          <h2 style={{ fontSize: 20, marginTop: 28 }}>{s.h}</h2>
          {s.p.length > 1 ? (
            <ul>
              {s.p.map((p) => (
                <li key={p}>{p}</li>
              ))}
            </ul>
          ) : (
            <p>{s.p[0]}</p>
          )}
        </section>
      ))}
    </main>
  );
}

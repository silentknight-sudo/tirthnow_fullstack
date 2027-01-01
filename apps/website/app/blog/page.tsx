import type { Metadata } from 'next';
import { SiteChrome } from '@/components/SiteChrome';
import { BlogList } from './BlogList';

export const metadata: Metadata = {
  title: 'Blog — Tirth Now',
  description:
    'Yatra guides, temple stories, festival dates and darshan tips for Braj and tirthas across India.',
};

export default function BlogPage() {
  return (
    <SiteChrome>
      <main className="cms">
        <section className="cms-hero">
          <p className="cms-kicker">Tirth Now blog</p>
          <h1>Stories and guides for your yatra</h1>
          <p>
            Temple history, festival dates, darshan tips and travel guides for Braj and tirthas
            across India.
          </p>
        </section>
        <BlogList />
      </main>
    </SiteChrome>
  );
}

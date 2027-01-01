import type { Metadata } from 'next';
import { SiteChrome } from '@/components/SiteChrome';
import { CareersList } from './CareersList';

export const metadata: Metadata = {
  title: 'Careers — Tirth Now',
  description:
    'Join the Tirth Now team and help pilgrims across Braj and India. See open roles in engineering, operations, content and more.',
};

export default function CareersPage() {
  return (
    <SiteChrome>
      <main className="cms">
        <section className="cms-hero">
          <p className="cms-kicker">Careers</p>
          <h1>Build the future of pilgrimage</h1>
          <p>
            We are a small team making every yatra easier: live aarti, darshan, stays, rides, seva
            and an AI guide in Indian languages. Come build it with us.
          </p>
          <div className="cms-values">
            <span>🙏 Serve pilgrims</span>
            <span>🚀 Ship fast, stay kind</span>
            <span>🏠 Braj + remote</span>
          </div>
        </section>
        <CareersList />
      </main>
    </SiteChrome>
  );
}

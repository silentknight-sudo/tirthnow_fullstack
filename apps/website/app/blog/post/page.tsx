import type { Metadata } from 'next';
import { Suspense } from 'react';
import { Loading, SiteChrome } from '@/components/SiteChrome';
import { PostView } from './PostView';

export const metadata: Metadata = { title: 'Blog — Tirth Now' };

export default function PostPage() {
  return (
    <SiteChrome>
      <main className="cms">
        <Suspense fallback={<Loading />}>
          <PostView />
        </Suspense>
      </main>
    </SiteChrome>
  );
}

'use client';

import { useSearchParams } from 'next/navigation';
import { useEffect, useState } from 'react';
import { Loading } from '@/components/SiteChrome';
import { cmsGet, istDate, type Post } from '@/lib/cms';

function setMeta(name: string, content: string) {
  let el = document.querySelector<HTMLMetaElement>(`meta[name="${name}"]`);
  if (!el) {
    el = document.createElement('meta');
    el.name = name;
    document.head.appendChild(el);
  }
  el.content = content;
}

export function PostView() {
  const slug = useSearchParams().get('slug') ?? '';
  const [post, setPost] = useState<Post | null>(null);
  const [state, setState] = useState<'loading' | 'missing' | 'error' | 'ok'>('loading');

  useEffect(() => {
    if (!slug) {
      setState('missing');
      return;
    }
    cmsGet<Post>(`posts/${encodeURIComponent(slug)}`)
      .then((p) => {
        setPost(p);
        setState('ok');
        document.title = `${p.seoTitle ?? p.title} — Tirth Now`;
        setMeta('description', p.seoDescription ?? p.excerpt);
      })
      .catch((e: unknown) => {
        setState(e instanceof Error && e.message === 'not_found' ? 'missing' : 'error');
      });
  }, [slug]);

  if (state === 'loading') return <Loading />;
  if (state !== 'ok' || !post)
    return (
      <div className="cms-empty cms-body">
        <h3>{state === 'missing' ? 'This story is not available' : 'Could not load this story'}</h3>
        <p>
          <a href="/blog/">← Back to the blog</a>
        </p>
      </div>
    );
  const share = typeof window === 'undefined' ? '' : window.location.href;
  return (
    <article className="post" lang={post.language}>
      <a className="post-back" href="/blog/">
        ← All stories
      </a>
      {post.tags.length > 0 && (
        <p className="cms-kicker">{post.tags.map((t) => `#${t}`).join('  ')}</p>
      )}
      <h1>{post.title}</h1>
      <p className="post-by">
        {post.authorName} · {istDate(post.publishedAt)} · {post.readMinutes} min read
      </p>
      {post.coverImageUrl && <img className="post-cover" src={post.coverImageUrl} alt="" />}
      <div className="cms-prose" dangerouslySetInnerHTML={{ __html: post.contentHtml }} />
      <div className="post-share">
        <span>Share</span>
        <a
          href={`https://wa.me/?text=${encodeURIComponent(`${post.title} ${share}`)}`}
          target="_blank"
          rel="noreferrer"
        >
          WhatsApp
        </a>
        <a
          href={`https://twitter.com/intent/tweet?url=${encodeURIComponent(share)}&text=${encodeURIComponent(post.title)}`}
          target="_blank"
          rel="noreferrer"
        >
          X
        </a>
        <a
          href={`https://www.facebook.com/sharer/sharer.php?u=${encodeURIComponent(share)}`}
          target="_blank"
          rel="noreferrer"
        >
          Facebook
        </a>
      </div>
      <div className="post-cta">
        <h3>Plan your yatra with Tirth Now</h3>
        <p>Live aarti times, darshan, stays, rides and an AI guide in your language.</p>
        <a className="btn" href="/#download">
          Get the app
        </a>
      </div>
    </article>
  );
}

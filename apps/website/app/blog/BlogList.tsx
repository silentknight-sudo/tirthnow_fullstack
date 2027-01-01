'use client';

import { useEffect, useMemo, useState } from 'react';
import { Loading } from '@/components/SiteChrome';
import { cmsGet, istDate, type List, type Post } from '@/lib/cms';

export function BlogList() {
  const [posts, setPosts] = useState<Post[] | null>(null);
  const [error, setError] = useState(false);
  const [tag, setTag] = useState<string | null>(null);
  const [q, setQ] = useState('');

  useEffect(() => {
    cmsGet<List<Post>>('posts?limit=50')
      .then((r) => {
        setPosts(r.data);
      })
      .catch(() => {
        setError(true);
      });
  }, []);

  const tags = useMemo(
    () => [...new Set((posts ?? []).flatMap((p) => p.tags))].slice(0, 12),
    [posts],
  );
  const needle = q.trim().toLowerCase();
  const shown = (posts ?? []).filter(
    (p) =>
      (!tag || p.tags.includes(tag)) &&
      (!needle ||
        p.title.toLowerCase().includes(needle) ||
        p.excerpt.toLowerCase().includes(needle)),
  );
  const [lead, ...rest] = shown;

  if (error)
    return (
      <p className="cms-muted cms-center">
        Could not load posts right now. Please try again later.
      </p>
    );
  if (!posts) return <Loading label="Loading stories…" />;
  if (posts.length === 0)
    return (
      <div className="cms-empty cms-body">
        <h3>First stories coming soon</h3>
        <p>Download the app for live aarti times and darshan updates meanwhile.</p>
      </div>
    );
  return (
    <section className="cms-body">
      <div className="cms-head">
        <input
          className="cms-search"
          type="search"
          placeholder="Search stories"
          value={q}
          onChange={(e) => {
            setQ(e.target.value);
          }}
        />
        {tags.length > 0 && (
          <div className="cms-chips">
            <button
              className={tag === null ? 'on' : ''}
              onClick={() => {
                setTag(null);
              }}
            >
              All
            </button>
            {tags.map((t) => (
              <button
                key={t}
                className={t === tag ? 'on' : ''}
                onClick={() => {
                  setTag(t);
                }}
              >
                #{t}
              </button>
            ))}
          </div>
        )}
      </div>
      {!lead ? (
        <p className="cms-muted cms-center">No stories match.</p>
      ) : (
        <>
          <a className="post-lead" href={`/blog/post/?slug=${lead.slug}`}>
            {lead.coverImageUrl ? (
              <img src={lead.coverImageUrl} alt="" />
            ) : (
              <div className="post-ph" />
            )}
            <div>
              <p className="cms-kicker">{lead.tags[0] ? `#${lead.tags[0]}` : 'Latest'}</p>
              <h2>{lead.title}</h2>
              <p>{lead.excerpt}</p>
              <p className="cms-muted">
                {lead.authorName} · {istDate(lead.publishedAt)} · {lead.readMinutes} min read
              </p>
            </div>
          </a>
          <div className="posts">
            {rest.map((p) => (
              <a key={p.id} className="post-card" href={`/blog/post/?slug=${p.slug}`}>
                {p.coverImageUrl ? (
                  <img src={p.coverImageUrl} alt="" />
                ) : (
                  <div className="post-ph" />
                )}
                <div className="post-txt">
                  <h3>{p.title}</h3>
                  <p>{p.excerpt}</p>
                  <p className="cms-muted">
                    {istDate(p.publishedAt)} · {p.readMinutes} min read
                  </p>
                </div>
              </a>
            ))}
          </div>
        </>
      )}
    </section>
  );
}

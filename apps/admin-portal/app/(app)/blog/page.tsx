'use client';

import { useQuery } from '@tanstack/react-query';
import { ExternalLink, FilePlus2, Pencil, Trash2 } from 'lucide-react';
import { useState } from 'react';
import { Tabs, useAction } from '../../../components/admin';
import { RichEditor } from '../../../components/RichEditor';
import {
  Badge,
  Button,
  Card,
  Empty,
  ErrorBox,
  Field,
  Input,
  PageHeader,
  Select,
  Spinner,
  Table,
  Textarea,
} from '../../../components/ui';
import { api, errorMessage } from '../../../lib/api';
import { istDateTime } from '../../../lib/format';
import type { components } from '@tirth-now/api-client';

type Post = components['schemas']['PostResponse'];
type Status = 'draft' | 'published' | 'archived';
const SITE = process.env.NEXT_PUBLIC_WEBSITE_URL ?? 'https://www.tirthnow.com';
const TABS = [
  ['all', 'All'],
  ['published', 'Published'],
  ['draft', 'Drafts'],
  ['archived', 'Archived'],
] as const;
const tone = { published: 'green', draft: 'orange', archived: 'gray' } as const;

interface Form {
  title: string;
  slug: string;
  excerpt: string;
  contentHtml: string;
  coverImageUrl: string;
  authorName: string;
  tags: string;
  language: string;
  seoTitle: string;
  seoDescription: string;
}
const empty: Form = {
  title: '',
  slug: '',
  excerpt: '',
  contentHtml: '',
  coverImageUrl: '',
  authorName: 'TirthNow Team',
  tags: '',
  language: 'en',
  seoTitle: '',
  seoDescription: '',
};
const toForm = (p: Post): Form => ({
  title: p.title,
  slug: p.slug,
  excerpt: p.excerpt,
  contentHtml: p.contentHtml,
  coverImageUrl: p.coverImageUrl ?? '',
  authorName: p.authorName,
  tags: p.tags.join(', '),
  language: p.language,
  seoTitle: p.seoTitle ?? '',
  seoDescription: p.seoDescription ?? '',
});

function problems(f: Form): string[] {
  const out: string[] = [];
  if (f.title.trim().length < 3) out.push('Title needs at least 3 characters.');
  if (f.excerpt.trim().length < 10) out.push('Summary needs at least 10 characters.');
  if (f.authorName.trim().length < 2) out.push('Author is required.');
  if (f.slug && !/^[a-z0-9]+(-[a-z0-9]+)*$/.test(f.slug))
    out.push('Web address: lowercase letters, numbers and dashes only.');
  if (f.coverImageUrl && !/^https:\/\//.test(f.coverImageUrl))
    out.push('Cover image must be an https:// link.');
  return out;
}

function Editor({ post, onDone }: { post: Post | null; onDone: () => void }) {
  const [f, setF] = useState<Form>(post ? toForm(post) : empty);
  const [shown, setShown] = useState<string[]>([]);
  const set = <K extends keyof Form>(k: K, v: Form[K]) => {
    setF((o) => ({ ...o, [k]: v }));
  };
  const save = useAction(
    async (status: Status) => {
      const bad = problems(f);
      setShown(bad);
      if (bad.length) return undefined;
      const body = {
        title: f.title.trim(),
        excerpt: f.excerpt.trim(),
        contentHtml: f.contentHtml,
        authorName: f.authorName.trim(),
        tags: f.tags
          .split(',')
          .map((t) => t.trim().toLowerCase())
          .filter(Boolean)
          .slice(0, 10),
        language: f.language as 'en' | 'hi',
        status,
        ...(f.slug ? { slug: f.slug } : {}),
        ...(f.coverImageUrl ? { coverImageUrl: f.coverImageUrl } : {}),
        ...(f.seoTitle ? { seoTitle: f.seoTitle } : {}),
        ...(f.seoDescription ? { seoDescription: f.seoDescription } : {}),
      };
      if (post)
        await api.PATCH('/v1/admin/cms/posts/{id}', { params: { path: { id: post.id } }, body });
      else await api.POST('/v1/admin/cms/posts', { body });
      onDone();
      return undefined;
    },
    [['cms-posts']],
  );

  return (
    <>
      <PageHeader
        title={post ? 'Edit post' : 'New post'}
        subtitle="Write, preview and publish to the website blog."
        actions={
          <Button variant="ghost" onClick={onDone}>
            Back to posts
          </Button>
        }
      />
      <div className="grid gap-4 xl:grid-cols-[1fr_340px]">
        <div className="space-y-4">
          <Card>
            <div className="space-y-3">
              <Field label="Title">
                <Input
                  value={f.title}
                  maxLength={160}
                  onChange={(e) => {
                    set('title', e.target.value);
                  }}
                  placeholder="Vrindavan in winter: a darshan guide"
                  className="text-lg font-semibold"
                />
              </Field>
              <Field label="Summary" hint="Shown on the blog list and in search results.">
                <Textarea
                  rows={2}
                  value={f.excerpt}
                  maxLength={400}
                  onChange={(e) => {
                    set('excerpt', e.target.value);
                  }}
                />
              </Field>
            </div>
          </Card>
          <RichEditor
            value={f.contentHtml}
            onChange={(h) => {
              set('contentHtml', h);
            }}
            placeholder="Write your story… use the toolbar for headings, lists, links, images and videos."
          />
        </div>
        <div className="space-y-4">
          <Card>
            <h2 className="mb-3 font-bold text-navy">Publish</h2>
            {shown.length > 0 && (
              <ul className="mb-3 list-disc rounded-xl bg-red-50 p-3 pl-6 text-xs text-sos">
                {shown.map((s) => (
                  <li key={s}>{s}</li>
                ))}
              </ul>
            )}
            <ErrorBox message={save.error} />
            <div className="flex flex-wrap gap-2">
              <Button loading={save.busy} onClick={() => save.run('published')}>
                {post?.status === 'published' ? 'Update' : 'Publish'}
              </Button>
              <Button variant="ghost" loading={save.busy} onClick={() => save.run('draft')}>
                {post?.status === 'published' ? 'Unpublish' : 'Save draft'}
              </Button>
            </div>
            {post?.status === 'published' && (
              <a
                className="mt-3 inline-flex items-center gap-1 text-sm text-saffron underline"
                href={`${SITE}/blog/post/?slug=${post.slug}`}
                target="_blank"
                rel="noreferrer"
              >
                View on website <ExternalLink className="h-3.5 w-3.5" />
              </a>
            )}
          </Card>
          <Card>
            <h2 className="mb-3 font-bold text-navy">Details</h2>
            <div className="space-y-3">
              <Field label="Cover image (https link)">
                <Input
                  value={f.coverImageUrl}
                  onChange={(e) => {
                    set('coverImageUrl', e.target.value.trim());
                  }}
                  placeholder="https://…/cover.jpg"
                />
              </Field>
              {/^https:\/\//.test(f.coverImageUrl) && (
                <img
                  src={f.coverImageUrl}
                  alt=""
                  className="aspect-video w-full rounded-xl object-cover"
                />
              )}
              <Field label="Author">
                <Input
                  value={f.authorName}
                  maxLength={80}
                  onChange={(e) => {
                    set('authorName', e.target.value);
                  }}
                />
              </Field>
              <Field label="Tags" hint="Comma separated, e.g. vrindavan, festivals">
                <Input
                  value={f.tags}
                  onChange={(e) => {
                    set('tags', e.target.value);
                  }}
                />
              </Field>
              <Field label="Language">
                <Select
                  value={f.language}
                  onChange={(e) => {
                    set('language', e.target.value);
                  }}
                >
                  <option value="en">English</option>
                  <option value="hi">हिन्दी</option>
                </Select>
              </Field>
              <Field label="Web address" hint="Leave empty to make one from the title.">
                <Input
                  value={f.slug}
                  maxLength={80}
                  onChange={(e) => {
                    set('slug', e.target.value.toLowerCase());
                  }}
                  placeholder="vrindavan-winter-guide"
                />
              </Field>
            </div>
          </Card>
          <Card>
            <h2 className="mb-3 font-bold text-navy">Google preview (SEO)</h2>
            <div className="space-y-3">
              <Field label="SEO title" hint={`${(f.seoTitle || f.title).length}/60`}>
                <Input
                  value={f.seoTitle}
                  maxLength={70}
                  onChange={(e) => {
                    set('seoTitle', e.target.value);
                  }}
                  placeholder={f.title}
                />
              </Field>
              <Field label="SEO description" hint={`${(f.seoDescription || f.excerpt).length}/160`}>
                <Textarea
                  rows={2}
                  value={f.seoDescription}
                  maxLength={170}
                  onChange={(e) => {
                    set('seoDescription', e.target.value);
                  }}
                  placeholder={f.excerpt}
                />
              </Field>
              <div className="rounded-xl border border-line p-3">
                <p className="truncate text-xs text-ok">
                  {SITE.replace('https://', '')}/blog/{f.slug || 'your-post'}
                </p>
                <p className="truncate text-[15px] text-[#1a0dab]">
                  {f.seoTitle || f.title || 'Post title'}
                </p>
                <p className="line-clamp-2 text-xs text-muted">
                  {f.seoDescription || f.excerpt || 'Summary of the post…'}
                </p>
              </div>
            </div>
          </Card>
        </div>
      </div>
    </>
  );
}

export default function Blog() {
  const [tab, setTab] = useState<(typeof TABS)[number][0]>('all');
  const [q, setQ] = useState('');
  const [editing, setEditing] = useState<Post | 'new' | null>(null);
  const list = useQuery({
    queryKey: ['cms-posts', tab, q],
    queryFn: async () => {
      const r = await api.GET('/v1/admin/cms/posts', {
        params: {
          query: { limit: 50, ...(tab !== 'all' ? { status: tab } : {}), ...(q ? { q } : {}) },
        },
      });
      return r.data ?? { data: [], total: 0 };
    },
  });
  const del = useAction(
    async (p: Post) => {
      if (!window.confirm(`Delete “${p.title}” for good?`)) return undefined;
      return api.DELETE('/v1/admin/cms/posts/{id}', { params: { path: { id: p.id } } });
    },
    [['cms-posts']],
  );

  if (editing)
    return (
      <Editor
        key={editing === 'new' ? 'new' : editing.id}
        post={editing === 'new' ? null : editing}
        onDone={() => {
          setEditing(null);
        }}
      />
    );
  return (
    <>
      <PageHeader
        title="Blog"
        subtitle="Articles on the website blog. Drafts stay private until you publish."
        actions={
          <Button
            onClick={() => {
              setEditing('new');
            }}
          >
            <FilePlus2 className="h-4 w-4" /> New post
          </Button>
        }
      />
      <div className="flex flex-wrap items-start justify-between gap-3">
        <Tabs value={tab} options={TABS} onChange={setTab} />
        <Input
          className="max-w-xs"
          placeholder="Search posts"
          value={q}
          onChange={(e) => {
            setQ(e.target.value);
          }}
        />
      </div>
      <ErrorBox message={del.error} />
      {list.isPending ? (
        <Spinner />
      ) : list.isError ? (
        <ErrorBox message={errorMessage(list.error)} />
      ) : list.data.data.length === 0 ? (
        <Empty title="No posts yet">Click “New post” to write the first article.</Empty>
      ) : (
        <Table head={['Post', 'Tags', 'Status', 'Updated', '']}>
          {list.data.data.map((p) => (
            <tr key={p.id} className="border-t border-line">
              <td className="p-3">
                <div className="flex items-center gap-3">
                  {p.coverImageUrl ? (
                    <img
                      src={p.coverImageUrl}
                      alt=""
                      className="h-10 w-16 rounded-lg object-cover"
                    />
                  ) : (
                    <div className="h-10 w-16 rounded-lg bg-paper-2" />
                  )}
                  <div>
                    <p className="font-semibold text-navy">{p.title}</p>
                    <p className="text-xs text-muted">
                      {p.authorName} · {p.readMinutes} min read
                    </p>
                  </div>
                </div>
              </td>
              <td className="p-3 text-xs text-muted">{p.tags.join(', ')}</td>
              <td className="p-3">
                <Badge tone={tone[p.status]}>{p.status}</Badge>
              </td>
              <td className="p-3 text-xs text-muted">{istDateTime(p.updatedAt)}</td>
              <td className="p-3 text-right">
                <div className="flex justify-end gap-1">
                  <Button
                    variant="ghost"
                    onClick={() => {
                      setEditing(p);
                    }}
                  >
                    <Pencil className="h-4 w-4" /> Edit
                  </Button>
                  <Button variant="ghost" onClick={() => del.run(p)} aria-label="Delete">
                    <Trash2 className="h-4 w-4 text-sos" />
                  </Button>
                </div>
              </td>
            </tr>
          ))}
        </Table>
      )}
    </>
  );
}

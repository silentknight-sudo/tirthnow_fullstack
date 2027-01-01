/** Careers and blog content, edited in the admin panel and read from the public API. */
export const API_BASE = (
  process.env.NEXT_PUBLIC_API_BASE_URL ?? 'https://tirthnow-api.onrender.com'
).replace(/\/$/, '');

export interface Job {
  id: string;
  slug: string;
  title: string;
  department: string;
  location: string;
  employmentType: string;
  experience: string | null;
  salaryRange: string | null;
  summary: string;
  descriptionHtml: string;
  applyEmail: string | null;
  applyUrl: string | null;
  publishedAt: string | null;
}

export interface Post {
  id: string;
  slug: string;
  title: string;
  excerpt: string;
  contentHtml: string;
  coverImageUrl: string | null;
  authorName: string;
  tags: string[];
  language: string;
  readMinutes: number;
  seoTitle: string | null;
  seoDescription: string | null;
  publishedAt: string | null;
}

export interface List<T> {
  data: T[];
  total: number;
}

export const JOB_TYPES: Record<string, string> = {
  full_time: 'Full time',
  part_time: 'Part time',
  contract: 'Contract',
  internship: 'Internship',
  freelance: 'Freelance',
};

export async function cmsGet<T>(path: string): Promise<T> {
  const r = await fetch(`${API_BASE}/v1/cms/${path}`, { headers: { Accept: 'application/json' } });
  if (r.status === 404) throw new Error('not_found');
  if (!r.ok) throw new Error(`HTTP ${String(r.status)}`);
  return (await r.json()) as T;
}

export function istDate(iso: string | null): string {
  if (!iso) return '';
  return new Date(iso).toLocaleDateString('en-IN', {
    timeZone: 'Asia/Kolkata',
    day: 'numeric',
    month: 'long',
    year: 'numeric',
  });
}

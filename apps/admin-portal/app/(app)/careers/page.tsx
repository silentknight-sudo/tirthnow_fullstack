'use client';

import { useQuery } from '@tanstack/react-query';
import type { components } from '@tirth-now/api-client';
import { BriefcaseBusiness, Pencil, Trash2 } from 'lucide-react';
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

type Job = components['schemas']['JobResponse'];
type Status = 'draft' | 'published' | 'archived';
type Kind = 'full_time' | 'part_time' | 'contract' | 'internship' | 'freelance';
const KINDS: [Kind, string][] = [
  ['full_time', 'Full time'],
  ['part_time', 'Part time'],
  ['contract', 'Contract'],
  ['internship', 'Internship'],
  ['freelance', 'Freelance'],
];
const kindLabel = Object.fromEntries(KINDS) as Record<string, string>;
const TABS = [
  ['all', 'All'],
  ['published', 'Open'],
  ['draft', 'Drafts'],
  ['archived', 'Closed'],
] as const;
const tone = { published: 'green', draft: 'orange', archived: 'gray' } as const;
const label = { published: 'Open', draft: 'Draft', archived: 'Closed' } as const;

interface Form {
  title: string;
  department: string;
  location: string;
  employmentType: Kind;
  experience: string;
  salaryRange: string;
  summary: string;
  descriptionHtml: string;
  applyEmail: string;
  applyUrl: string;
}
const empty: Form = {
  title: '',
  department: '',
  location: 'Mathura / Vrindavan',
  employmentType: 'full_time',
  experience: '',
  salaryRange: '',
  summary: '',
  descriptionHtml:
    '<h2>About the role</h2><p></p><h2>What you will do</h2><ul><li></li></ul><h2>What we are looking for</h2><ul><li></li></ul>',
  applyEmail: '',
  applyUrl: '',
};
const toForm = (j: Job): Form => ({
  title: j.title,
  department: j.department,
  location: j.location,
  employmentType: j.employmentType as Kind,
  experience: j.experience ?? '',
  salaryRange: j.salaryRange ?? '',
  summary: j.summary,
  descriptionHtml: j.descriptionHtml,
  applyEmail: j.applyEmail ?? '',
  applyUrl: j.applyUrl ?? '',
});

function problems(f: Form): string[] {
  const out: string[] = [];
  if (f.title.trim().length < 3) out.push('Job title needs at least 3 characters.');
  if (f.department.trim().length < 2) out.push('Department is required.');
  if (f.location.trim().length < 2) out.push('Location is required.');
  if (f.summary.trim().length < 10) out.push('Short summary needs at least 10 characters.');
  if (!f.applyEmail && !f.applyUrl) out.push('Add an email or a link where people apply.');
  if (f.applyEmail && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(f.applyEmail))
    out.push('Apply email is not valid.');
  if (f.applyUrl && !/^https:\/\//.test(f.applyUrl))
    out.push('Apply link must start with https://');
  return out;
}

function Editor({ job, onDone }: { job: Job | null; onDone: () => void }) {
  const [f, setF] = useState<Form>(job ? toForm(job) : empty);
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
        department: f.department.trim(),
        location: f.location.trim(),
        employmentType: f.employmentType,
        summary: f.summary.trim(),
        descriptionHtml: f.descriptionHtml,
        status,
        ...(f.experience ? { experience: f.experience.trim() } : {}),
        ...(f.salaryRange ? { salaryRange: f.salaryRange.trim() } : {}),
        ...(f.applyEmail ? { applyEmail: f.applyEmail.trim() } : {}),
        ...(f.applyUrl ? { applyUrl: f.applyUrl.trim() } : {}),
      };
      if (job)
        await api.PATCH('/v1/admin/cms/jobs/{id}', { params: { path: { id: job.id } }, body });
      else await api.POST('/v1/admin/cms/jobs', { body });
      onDone();
      return undefined;
    },
    [['cms-jobs']],
  );

  return (
    <>
      <PageHeader
        title={job ? 'Edit job' : 'New job opening'}
        subtitle="Open jobs show on the website careers page."
        actions={
          <Button variant="ghost" onClick={onDone}>
            Back to jobs
          </Button>
        }
      />
      <div className="grid gap-4 xl:grid-cols-[1fr_340px]">
        <div className="space-y-4">
          <Card>
            <div className="grid gap-3 md:grid-cols-2">
              <Field label="Job title">
                <Input
                  value={f.title}
                  maxLength={120}
                  onChange={(e) => {
                    set('title', e.target.value);
                  }}
                  placeholder="Flutter Developer"
                />
              </Field>
              <Field label="Department">
                <Input
                  value={f.department}
                  maxLength={60}
                  onChange={(e) => {
                    set('department', e.target.value);
                  }}
                  placeholder="Engineering"
                />
              </Field>
              <Field label="Location">
                <Input
                  value={f.location}
                  maxLength={80}
                  onChange={(e) => {
                    set('location', e.target.value);
                  }}
                />
              </Field>
              <Field label="Type">
                <Select
                  value={f.employmentType}
                  onChange={(e) => {
                    set('employmentType', e.target.value as Kind);
                  }}
                >
                  {KINDS.map(([v, l]) => (
                    <option key={v} value={v}>
                      {l}
                    </option>
                  ))}
                </Select>
              </Field>
              <Field label="Experience" hint="Optional, e.g. 2–4 years">
                <Input
                  value={f.experience}
                  maxLength={60}
                  onChange={(e) => {
                    set('experience', e.target.value);
                  }}
                />
              </Field>
              <Field label="Salary" hint="Optional, e.g. ₹4–6 LPA">
                <Input
                  value={f.salaryRange}
                  maxLength={60}
                  onChange={(e) => {
                    set('salaryRange', e.target.value);
                  }}
                />
              </Field>
            </div>
            <div className="mt-3">
              <Field label="Short summary" hint="One or two lines shown on the job card.">
                <Textarea
                  rows={2}
                  value={f.summary}
                  maxLength={300}
                  onChange={(e) => {
                    set('summary', e.target.value);
                  }}
                />
              </Field>
            </div>
          </Card>
          <RichEditor
            value={f.descriptionHtml}
            onChange={(h) => {
              set('descriptionHtml', h);
            }}
            placeholder="Describe the role, responsibilities and requirements…"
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
                {job?.status === 'published' ? 'Update' : 'Publish'}
              </Button>
              <Button variant="secondary" loading={save.busy} onClick={() => save.run('draft')}>
                Save draft
              </Button>
              {job?.status === 'published' && (
                <Button variant="ghost" loading={save.busy} onClick={() => save.run('archived')}>
                  Close job
                </Button>
              )}
            </div>
          </Card>
          <Card>
            <h2 className="mb-3 font-bold text-navy">How people apply</h2>
            <div className="space-y-3">
              <Field label="Email">
                <Input
                  type="email"
                  value={f.applyEmail}
                  onChange={(e) => {
                    set('applyEmail', e.target.value.trim());
                  }}
                  placeholder="careers@tirthnow.com"
                />
              </Field>
              <Field label="Or an application link" hint="Google Form, Naukri, LinkedIn… (https)">
                <Input
                  value={f.applyUrl}
                  onChange={(e) => {
                    set('applyUrl', e.target.value.trim());
                  }}
                  placeholder="https://forms.gle/…"
                />
              </Field>
            </div>
          </Card>
        </div>
      </div>
    </>
  );
}

export default function Careers() {
  const [tab, setTab] = useState<(typeof TABS)[number][0]>('all');
  const [editing, setEditing] = useState<Job | 'new' | null>(null);
  const list = useQuery({
    queryKey: ['cms-jobs', tab],
    queryFn: async () => {
      const r = await api.GET('/v1/admin/cms/jobs', {
        params: { query: { limit: 50, ...(tab !== 'all' ? { status: tab } : {}) } },
      });
      return r.data ?? { data: [], total: 0 };
    },
  });
  const del = useAction(
    async (j: Job) => {
      if (!window.confirm(`Delete “${j.title}” for good?`)) return undefined;
      return api.DELETE('/v1/admin/cms/jobs/{id}', { params: { path: { id: j.id } } });
    },
    [['cms-jobs']],
  );

  if (editing)
    return (
      <Editor
        key={editing === 'new' ? 'new' : editing.id}
        job={editing === 'new' ? null : editing}
        onDone={() => {
          setEditing(null);
        }}
      />
    );
  return (
    <>
      <PageHeader
        title="Careers"
        subtitle="Job openings on the website careers page."
        actions={
          <Button
            onClick={() => {
              setEditing('new');
            }}
          >
            <BriefcaseBusiness className="h-4 w-4" /> New job
          </Button>
        }
      />
      <Tabs value={tab} options={TABS} onChange={setTab} />
      <ErrorBox message={del.error} />
      {list.isPending ? (
        <Spinner />
      ) : list.isError ? (
        <ErrorBox message={errorMessage(list.error)} />
      ) : list.data.data.length === 0 ? (
        <Empty title="No jobs yet">Click “New job” to list your first opening.</Empty>
      ) : (
        <Table head={['Role', 'Type', 'Location', 'Status', 'Updated', '']}>
          {list.data.data.map((j) => (
            <tr key={j.id} className="border-t border-line">
              <td className="p-3">
                <p className="font-semibold text-navy">{j.title}</p>
                <p className="text-xs text-muted">{j.department}</p>
              </td>
              <td className="p-3 text-sm">{kindLabel[j.employmentType] ?? j.employmentType}</td>
              <td className="p-3 text-sm">{j.location}</td>
              <td className="p-3">
                <Badge tone={tone[j.status]}>{label[j.status]}</Badge>
              </td>
              <td className="p-3 text-xs text-muted">{istDateTime(j.updatedAt)}</td>
              <td className="p-3 text-right">
                <div className="flex justify-end gap-1">
                  <Button
                    variant="ghost"
                    onClick={() => {
                      setEditing(j);
                    }}
                  >
                    <Pencil className="h-4 w-4" /> Edit
                  </Button>
                  <Button variant="ghost" onClick={() => del.run(j)} aria-label="Delete">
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

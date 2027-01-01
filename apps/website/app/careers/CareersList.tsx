'use client';

import { useEffect, useMemo, useState } from 'react';
import { Loading } from '@/components/SiteChrome';
import { cmsGet, istDate, JOB_TYPES, type Job, type List } from '@/lib/cms';

export function CareersList() {
  const [jobs, setJobs] = useState<Job[] | null>(null);
  const [error, setError] = useState(false);
  const [dept, setDept] = useState('all');
  const [open, setOpen] = useState<string | null>(null);

  useEffect(() => {
    cmsGet<List<Job>>('jobs?limit=50')
      .then((r) => {
        setJobs(r.data);
        const hash = window.location.hash.slice(1);
        if (hash && r.data.some((j) => j.slug === hash)) setOpen(hash);
      })
      .catch(() => {
        setError(true);
      });
  }, []);

  const depts = useMemo(() => ['all', ...new Set((jobs ?? []).map((j) => j.department))], [jobs]);
  const shown = (jobs ?? []).filter((j) => dept === 'all' || j.department === dept);

  if (error)
    return (
      <p className="cms-muted cms-center">
        Could not load openings right now. Please try again later.
      </p>
    );
  if (!jobs) return <Loading label="Loading open roles…" />;
  return (
    <section className="cms-body">
      <div className="cms-head">
        <h2>
          Open roles <span className="cms-count">{jobs.length}</span>
        </h2>
        {depts.length > 2 && (
          <div className="cms-chips">
            {depts.map((d) => (
              <button
                key={d}
                className={d === dept ? 'on' : ''}
                onClick={() => {
                  setDept(d);
                }}
              >
                {d === 'all' ? 'All teams' : d}
              </button>
            ))}
          </div>
        )}
      </div>
      {shown.length === 0 ? (
        <div className="cms-empty">
          <h3>No open roles right now</h3>
          <p>
            We still love to hear from good people. Write to us at{' '}
            <a href="mailto:careers@tirthnow.com">careers@tirthnow.com</a>.
          </p>
        </div>
      ) : (
        <div className="jobs">
          {shown.map((j) => {
            const isOpen = open === j.slug;
            const apply =
              j.applyUrl ??
              (j.applyEmail
                ? `mailto:${j.applyEmail}?subject=${encodeURIComponent(`Application: ${j.title}`)}`
                : null);
            return (
              <article key={j.id} id={j.slug} className={`job${isOpen ? ' open' : ''}`}>
                <button
                  className="job-top"
                  aria-expanded={isOpen}
                  onClick={() => {
                    setOpen(isOpen ? null : j.slug);
                    history.replaceState(null, '', isOpen ? ' ' : `#${j.slug}`);
                  }}
                >
                  <div>
                    <p className="job-dept">{j.department}</p>
                    <h3>{j.title}</h3>
                    <p className="job-sum">{j.summary}</p>
                    <div className="job-meta">
                      <span>📍 {j.location}</span>
                      <span>🕒 {JOB_TYPES[j.employmentType] ?? j.employmentType}</span>
                      {j.experience && <span>🎓 {j.experience}</span>}
                      {j.salaryRange && <span>💰 {j.salaryRange}</span>}
                    </div>
                  </div>
                  <span className="job-plus" aria-hidden>
                    {isOpen ? '−' : '+'}
                  </span>
                </button>
                {isOpen && (
                  <div className="job-more">
                    <div
                      className="cms-prose"
                      dangerouslySetInnerHTML={{ __html: j.descriptionHtml }}
                    />
                    <div className="job-apply">
                      {apply && (
                        <a
                          className="btn"
                          href={apply}
                          target={j.applyUrl ? '_blank' : undefined}
                          rel="noreferrer"
                        >
                          Apply now
                        </a>
                      )}
                      <span className="cms-muted">Posted {istDate(j.publishedAt)}</span>
                    </div>
                  </div>
                )}
              </article>
            );
          })}
        </div>
      )}
    </section>
  );
}

import type { ReactNode } from 'react';

/** Header and footer for the inner pages (blog, careers). */
export function SiteChrome({ children }: { children: ReactNode }) {
  return (
    <>
      <header className="sub-nav">
        <a href="/" className="brand">
          <img src="/logo.png" alt="" width={34} height={34} />
          <span>
            Tirth<b>Now</b>
          </span>
        </a>
        <nav>
          <a href="/">Home</a>
          <a href="/blog/">Blog</a>
          <a href="/careers/">Careers</a>
          <a className="btn small" href="/#download">
            Get the app
          </a>
        </nav>
      </header>
      {children}
      <footer className="footer">
        <div className="brand">
          <img src="/logo.png" alt="" width={36} height={36} />
          <span>Tirth Now</span>
        </div>
        <p className="muted">
          <a href="/blog/">Blog</a> · <a href="/careers/">Careers</a> ·{' '}
          <a href="/legal/privacy/">Privacy</a> · <a href="/legal/terms/">Terms</a> · ©{' '}
          {new Date().getFullYear()} Tirth Now
        </p>
      </footer>
    </>
  );
}

export function Loading({ label = 'Loading…' }: { label?: string }) {
  return <p className="cms-muted cms-center">{label}</p>;
}

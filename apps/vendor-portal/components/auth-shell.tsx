import type { ReactNode } from 'react';

/** Split screen with the Braj art on the left; used by every signed-out page. */
export function AuthShell({
  title,
  subtitle,
  children,
}: {
  title: string;
  subtitle?: string;
  children: ReactNode;
}) {
  return (
    <main className="flex min-h-screen">
      <aside className="relative hidden w-[46%] overflow-hidden bg-navy-900 lg:block">
        <img
          src={`${process.env.NEXT_PUBLIC_BASE_PATH ?? ''}/hero.jpg`}
          alt=""
          className="absolute inset-0 h-full w-full object-cover opacity-80"
        />
        <div className="absolute inset-0 bg-gradient-to-t from-navy-900 via-navy-900/40 to-transparent" />
        <img
          src={`${process.env.NEXT_PUBLIC_BASE_PATH ?? ''}/feather.png`}
          alt=""
          className="pointer-events-none absolute -right-8 top-10 w-40 rotate-[20deg] opacity-80"
        />
        <div className="absolute inset-x-0 bottom-0 p-12 text-white">
          <p className="text-xs font-semibold uppercase tracking-[0.25em] text-gold-soft">
            Tirth Now partners
          </p>
          <h2 className="mt-3 font-display text-5xl font-bold leading-tight">
            Serve every pilgrim
            <br />
            who comes to Braj.
          </h2>
          <p className="mt-4 max-w-md text-sm text-white/75">
            Stays, cabs, food, pandit ji and temple store — manage listings, bookings and payouts in
            one place.
          </p>
        </div>
      </aside>
      <section className="flex flex-1 items-center justify-center px-4 py-10">
        <div className="w-full max-w-md animate-rise">
          <div className="mb-8 flex items-center gap-3">
            <span className="flex h-12 w-12 items-center justify-center rounded-2xl bg-white shadow-card">
              <img src={`${process.env.NEXT_PUBLIC_BASE_PATH ?? ''}/logo.png`} alt="" width={34} height={34} />
            </span>
            <div>
              <p className="font-display text-3xl font-bold leading-none text-navy">
                Tirth<span className="text-saffron">Now</span>
              </p>
              <p className="mt-1 text-[10px] font-semibold uppercase tracking-[0.2em] text-muted">
                Partner portal
              </p>
            </div>
          </div>
          <div className="rounded-[28px] border border-line bg-white/95 p-8 shadow-card">
            <h1 className="font-display text-4xl font-bold text-navy">{title}</h1>
            {subtitle && <p className="mt-1 text-sm text-muted">{subtitle}</p>}
            <div className="mt-3 flex items-center gap-2" aria-hidden>
              <span className="h-px w-8 bg-gold" />
              <span className="h-1.5 w-1.5 rotate-45 bg-gold" />
            </div>
            <div className="mt-6">{children}</div>
          </div>
          <p className="mt-6 text-center text-xs text-muted">
            राधे राधे · Made for the pilgrims of Braj
          </p>
        </div>
      </section>
    </main>
  );
}

'use client';

import {
  CalendarDays,
  ClipboardList,
  LayoutDashboard,
  LogOut,
  Menu,
  MessageSquareText,
  Settings,
  Store,
  Users,
  Wallet,
  X,
} from 'lucide-react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { type ReactNode, useState } from 'react';
import { Badge, Spinner } from '../../components/ui';
import { type Permission, VendorProvider, useSignOut, useUser, useVendor } from '../../lib/session';
import { vendorStatusLabel, vendorTone } from '../../lib/status';

interface NavItem {
  href: string;
  label: string;
  icon: typeof LayoutDashboard;
  perm?: Permission;
  hotelOnly?: boolean;
}

const NAV: NavItem[] = [
  { href: '/dashboard/', label: 'Dashboard', icon: LayoutDashboard },
  { href: '/orders/', label: 'Bookings', icon: ClipboardList },
  { href: '/listings/', label: 'Listings', icon: Store },
  { href: '/calendar/', label: 'Room calendar', icon: CalendarDays, hotelOnly: true },
  { href: '/payouts/', label: 'Payouts', icon: Wallet, perm: 'finance.view' },
  { href: '/reviews/', label: 'Reviews', icon: MessageSquareText },
  { href: '/team/', label: 'Team', icon: Users },
  { href: '/settings/', label: 'Business & KYC', icon: Settings },
];

function initials(name: string): string {
  return name
    .split(/[\s@.]+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((p) => p[0]?.toUpperCase() ?? '')
    .join('');
}

function TopBar() {
  const path = usePathname();
  const { vendor } = useVendor();
  const item = NAV.find((n) => path.startsWith(n.href));
  const today = new Intl.DateTimeFormat('en-IN', {
    weekday: 'long',
    day: 'numeric',
    month: 'long',
    timeZone: 'Asia/Kolkata',
  }).format(new Date());
  return (
    <div className="mb-6 hidden items-center justify-between gap-4 lg:flex">
      <p className="text-xs font-semibold uppercase tracking-widest text-muted">
        <span className="text-gold">✦</span> {item?.label ?? 'Partner portal'}
      </p>
      <div className="flex items-center gap-3">
        <span className="rounded-full border border-line bg-white/80 px-3 py-1.5 text-xs font-medium text-muted">
          {today}
        </span>
        <Badge tone={vendorTone[vendor.status] ?? 'gray'}>{vendorStatusLabel[vendor.status]}</Badge>
      </div>
    </div>
  );
}

function Sidebar({ onNavigate }: { onNavigate?: () => void }) {
  const path = usePathname();
  const { vendor, vendors, switchTo, can } = useVendor();
  const user = useUser();
  const signOut = useSignOut();
  const items = NAV.filter(
    (n) =>
      (!n.perm || can(n.perm)) &&
      (!n.hotelOnly || vendor.type === 'hotel' || vendor.type === 'multi'),
  );
  return (
    <div className="flex h-full flex-col">
      <div className="flex items-center gap-3 px-5 pb-5 pt-6">
        <span className="flex h-11 w-11 items-center justify-center rounded-2xl bg-white/95 shadow-lg shadow-black/20">
          <img src={`${process.env.NEXT_PUBLIC_BASE_PATH ?? ''}/logo.png`} alt="" width={30} height={30} />
        </span>
        <div>
          <p className="font-display text-2xl font-bold leading-none text-white">
            Tirth<span className="text-gold">Now</span>
          </p>
          <p className="mt-1 text-[10px] font-semibold uppercase tracking-[0.2em] text-gold-soft/80">
            Partner portal
          </p>
        </div>
      </div>
      <div className="mx-4 mb-5 rounded-2xl border border-white/10 bg-white/[0.06] p-3 backdrop-blur">
        <p className="mb-1 text-[10px] font-semibold uppercase tracking-widest text-white/50">
          Your business
        </p>
        {vendors.length > 1 ? (
          <select
            aria-label="Business"
            value={vendor.id}
            onChange={(e) => {
              switchTo(e.target.value);
            }}
            className="w-full rounded-lg bg-white/90 px-2 py-1 text-sm text-ink"
          >
            {vendors.map((v) => (
              <option key={v.id} value={v.id}>
                {v.displayName}
              </option>
            ))}
          </select>
        ) : (
          <p className="truncate text-sm font-semibold text-white">{vendor.displayName}</p>
        )}
        <div className="mt-2">
          <Badge tone={vendorTone[vendor.status] ?? 'gray'}>
            {vendorStatusLabel[vendor.status]}
          </Badge>
        </div>
      </div>
      <p className="px-6 pb-2 text-[10px] font-semibold uppercase tracking-widest text-white/40">
        Manage
      </p>
      <nav className="flex-1 space-y-1 overflow-y-auto px-3">
        {items.map(({ href, label, icon: Icon }) => {
          const active = path.startsWith(href);
          return (
            <Link
              key={href}
              href={href}
              onClick={onNavigate}
              className={`group relative flex items-center gap-3 rounded-2xl px-3 py-2.5 text-sm font-medium transition ${
                active
                  ? 'bg-gradient-to-r from-white to-cream text-navy shadow-lg shadow-black/20'
                  : 'text-white/75 hover:bg-white/[0.08] hover:text-white'
              }`}
            >
              {active && (
                <span className="absolute -left-3 top-2 bottom-2 w-1 rounded-r-full bg-gold" />
              )}
              <span
                className={`flex h-8 w-8 items-center justify-center rounded-xl transition ${
                  active
                    ? 'bg-gradient-to-br from-saffron-soft to-saffron text-white'
                    : 'bg-white/[0.06] group-hover:bg-white/10'
                }`}
              >
                <Icon className="h-4 w-4" aria-hidden />
              </span>
              {label}
            </Link>
          );
        })}
      </nav>
      <div className="relative m-3 overflow-hidden rounded-2xl border border-white/10 bg-white/[0.06] p-3">
        <img
          src={`${process.env.NEXT_PUBLIC_BASE_PATH ?? ''}/feather.png`}
          alt=""
          className="pointer-events-none absolute -right-6 -top-4 w-20 rotate-12 opacity-30"
        />
        <div className="flex items-center gap-3">
          <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-gradient-to-br from-gold to-saffron text-sm font-bold text-white">
            {initials(user?.displayName ?? user?.email ?? '?')}
          </span>
          <div className="min-w-0">
            <p className="truncate text-sm font-semibold text-white">
              {user?.displayName ?? user?.email}
            </p>
            <p className="truncate text-xs text-white/55">{user?.email}</p>
          </div>
        </div>
        <button
          onClick={() => void signOut()}
          className="mt-3 flex w-full items-center justify-center gap-2 rounded-xl border border-white/15 py-1.5 text-xs font-semibold text-white/80 transition hover:bg-white/10 hover:text-white"
        >
          <LogOut className="h-3.5 w-3.5" aria-hidden /> Sign out
        </button>
      </div>
    </div>
  );
}

function Shell({ children }: { children: ReactNode }) {
  const [open, setOpen] = useState(false);
  return (
    <div className="min-h-screen lg:flex">
      <aside className="hidden w-72 shrink-0 bg-[radial-gradient(120%_60%_at_0%_0%,#27508A_0%,#1C3C6B_45%,#0C1A30_100%)] lg:block">
        <div className="sticky top-0 h-screen">
          <Sidebar />
        </div>
      </aside>
      <header className="sticky top-0 z-30 flex items-center justify-between bg-navy/95 px-4 py-3 backdrop-blur lg:hidden">
        <p className="flex items-center gap-2 font-display text-2xl font-bold text-white">
          <img
            src={`${process.env.NEXT_PUBLIC_BASE_PATH ?? ''}/logo.png`}
            alt=""
            width={26}
            height={26}
            className="rounded-lg bg-white p-0.5"
          />
          Tirth<span className="-ml-2 text-gold">Now</span>
        </p>
        <button
          aria-label="Open menu"
          onClick={() => {
            setOpen(true);
          }}
          className="text-white"
        >
          <Menu />
        </button>
      </header>
      {open && (
        <div className="fixed inset-0 z-40 lg:hidden">
          <div
            className="absolute inset-0 bg-ink/50"
            onClick={() => {
              setOpen(false);
            }}
          />
          <aside className="absolute inset-y-0 left-0 w-72 bg-[radial-gradient(120%_60%_at_0%_0%,#27508A_0%,#1C3C6B_45%,#0C1A30_100%)]">
            <button
              aria-label="Close menu"
              onClick={() => {
                setOpen(false);
              }}
              className="absolute right-3 top-4 text-white"
            >
              <X />
            </button>
            <Sidebar
              onNavigate={() => {
                setOpen(false);
              }}
            />
          </aside>
        </div>
      )}
      <main className="min-w-0 flex-1 px-4 py-6 sm:px-8 lg:px-10 lg:py-8">
        <div className="mx-auto max-w-6xl">
          <TopBar />
          {children}
        </div>
      </main>
    </div>
  );
}

export default function AppLayout({ children }: { children: ReactNode }) {
  return (
    <VendorProvider
      fallback={
        <div className="p-8">
          <Spinner />
        </div>
      }
    >
      <Shell>{children}</Shell>
    </VendorProvider>
  );
}

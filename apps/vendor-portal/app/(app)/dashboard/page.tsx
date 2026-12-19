'use client';

import {
  BadgeIndianRupee,
  BellRing,
  CalendarCheck,
  CheckCircle2,
  Circle,
  Star,
  Wallet,
} from 'lucide-react';
import { useState } from 'react';
import Link from 'next/link';
import { OrderActions } from '../../../components/order-actions';
import { Badge, Button, Card, Empty, Spinner, Stat } from '../../../components/ui';
import { rupees, istDateTime, titleCase } from '../../../lib/format';
import { useAnalytics, useBankAccounts, useEarnings } from '../../../lib/finance';
import { availableActions, guestLabel, useVendorOrders } from '../../../lib/orders';
import { useVendor } from '../../../lib/session';
import { vendorStatusLabel, vendorTone } from '../../../lib/status';

function Step({ done, children, href }: { done: boolean; children: string; href: string }) {
  const Icon = done ? CheckCircle2 : Circle;
  return (
    <li>
      <Link href={href} className="flex items-center gap-3 rounded-xl px-2 py-2 hover:bg-paper">
        <Icon className={`h-5 w-5 ${done ? 'text-ok' : 'text-muted'}`} aria-hidden />
        <span className={done ? 'text-muted line-through' : 'font-medium'}>{children}</span>
      </Link>
    </li>
  );
}

function SalesCard({ vid, showMoney }: { vid: string; showMoney: boolean }) {
  const [days, setDays] = useState<7 | 30 | 90>(30);
  const a = useAnalytics(vid, days);
  const daily = a.data?.daily ?? [];
  const metric = (d: { earningsPaise: number; orders: number }) =>
    showMoney ? d.earningsPaise : d.orders;
  const max = Math.max(1, ...daily.map(metric));
  return (
    <Card className="mb-6">
      <div className="mb-5 flex flex-wrap items-center justify-between gap-3">
        <div>
          <h2 className="font-display text-2xl font-bold text-navy">
            {showMoney ? 'Earnings' : 'Bookings'}
          </h2>
          <p className="text-sm text-muted">Last {days} days</p>
        </div>
        <div className="flex rounded-full border border-line bg-cream p-1 text-xs font-semibold">
          {([7, 30, 90] as const).map((d) => (
            <button
              key={d}
              onClick={() => {
                setDays(d);
              }}
              className={`rounded-full px-3 py-1 transition ${
                d === days ? 'bg-navy text-white shadow' : 'text-muted hover:text-navy'
              }`}
            >
              {d}d
            </button>
          ))}
        </div>
      </div>
      {a.isLoading ? (
        <Spinner />
      ) : !a.data ? (
        <Empty title="No data yet" />
      ) : (
        <>
          <div className="mb-6 grid grid-cols-2 gap-4 sm:grid-cols-4">
            {[
              ['Bookings', String(a.data.ordersCount)],
              ...(showMoney
                ? [
                    ['You earned', rupees(a.data.earningsPaise)],
                    ['Average booking', rupees(a.data.avgOrderPaise)],
                  ]
                : []),
              [
                'Rating',
                a.data.ratingCount > 0
                  ? `${a.data.ratingAverage.toFixed(1)} ★ (${a.data.ratingCount})`
                  : '—',
              ],
            ].map(([label, value]) => (
              <div key={label} className="rounded-2xl bg-cream px-4 py-3">
                <p className="text-[11px] font-semibold uppercase tracking-wider text-muted">
                  {label}
                </p>
                <p className="mt-1 text-lg font-bold text-navy">{value}</p>
              </div>
            ))}
          </div>
          <div className="flex h-40 items-end gap-[3px]" role="img" aria-label="Daily chart">
            {daily.map((d) => (
              <div key={d.date} className="group relative flex h-full flex-1 items-end">
                <div
                  className="w-full rounded-t-md bg-gradient-to-t from-saffron to-gold-soft transition group-hover:from-navy group-hover:to-navy-600"
                  style={{ height: `${Math.max(3, (metric(d) / max) * 100)}%` }}
                />
                <span className="pointer-events-none absolute -top-8 left-1/2 z-10 hidden -translate-x-1/2 whitespace-nowrap rounded-lg bg-navy px-2 py-1 text-[11px] text-white group-hover:block">
                  {d.date.slice(5)} · {showMoney ? rupees(d.earningsPaise) : `${d.orders} bookings`}
                </span>
              </div>
            ))}
          </div>
          {a.data.topItems.length > 0 && (
            <div className="mt-6">
              <p className="mb-2 flex items-center gap-2 text-xs font-semibold uppercase tracking-wider text-muted">
                <Star className="h-3.5 w-3.5 text-gold" aria-hidden /> Top sellers
              </p>
              <ul className="divide-y divide-line">
                {a.data.topItems.slice(0, 5).map((t) => (
                  <li key={t.name} className="flex justify-between py-2 text-sm">
                    <span className="font-medium text-ink">{t.name}</span>
                    <span className="text-muted">
                      {t.quantity} sold{showMoney ? ` · ${rupees(t.salesPaise)}` : ''}
                    </span>
                  </li>
                ))}
              </ul>
            </div>
          )}
        </>
      )}
    </Card>
  );
}

export default function DashboardPage() {
  const { vendor, vid, can } = useVendor();
  const showMoney = can('finance.view');
  const earnings = useEarnings(vid, showMoney);
  const bank = useBankAccounts(vid);
  const orders = useVendorOrders(vid, 'confirmed');
  const needsAction = (orders.data?.data ?? []).filter((o) =>
    availableActions(o).includes('accept'),
  );
  const upcoming = (orders.data?.data ?? [])
    .filter((o) => !availableActions(o).includes('accept'))
    .slice(0, 5);
  const onboarding = vendor.status === 'draft' || vendor.status === 'kyc_rejected';

  return (
    <>
      <section className="animate-rise relative mb-8 overflow-hidden rounded-[32px] bg-[radial-gradient(120%_120%_at_0%_0%,#27508A_0%,#1C3C6B_50%,#0C1A30_100%)] p-8 text-white shadow-lift">
        <img
          src={`${process.env.NEXT_PUBLIC_BASE_PATH ?? ''}/krishna_line.jpg`}
          alt=""
          className="pointer-events-none absolute -right-4 top-0 h-full w-1/2 object-cover opacity-30 mix-blend-screen [mask-image:linear-gradient(to_left,black,transparent)]"
        />
        <img
          src={`${process.env.NEXT_PUBLIC_BASE_PATH ?? ''}/feather.png`}
          alt=""
          className="pointer-events-none absolute -bottom-12 right-10 w-28 rotate-[25deg] opacity-80"
        />
        <p className="text-xs font-semibold uppercase tracking-[0.25em] text-gold-soft">
          राधे राधे
        </p>
        <h1 className="mt-2 font-display text-4xl font-bold leading-tight sm:text-5xl">
          Namaste, {vendor.displayName}
        </h1>
        <p className="mt-2 max-w-lg text-sm text-white/75">
          {needsAction.length > 0
            ? `${needsAction.length} booking${needsAction.length === 1 ? '' : 's'} waiting for you to accept.`
            : 'You are all caught up. Here is how your business is doing.'}
        </p>
        <div className="mt-5 flex flex-wrap items-center gap-3">
          <Badge tone={vendorTone[vendor.status] ?? 'gray'}>
            {vendorStatusLabel[vendor.status]}
          </Badge>
          <Link href="/orders/">
            <Button variant="accent">Open bookings</Button>
          </Link>
          <Link href="/listings/">
            <Button
              className="border-white/30 bg-white/10 text-white hover:bg-white/20"
              variant="ghost"
            >
              Manage listings
            </Button>
          </Link>
        </div>
      </section>

      {onboarding && (
        <Card className="mb-6 border-saffron/40 bg-[#FFF7EE]">
          <h2 className="font-display text-2xl font-bold text-navy">
            Finish setting up to go live
          </h2>
          <p className="mb-3 text-sm text-muted">
            Our team reviews your documents within 2 working days.
          </p>
          <ol className="space-y-1 text-sm">
            <Step done={Boolean(vendor.pan)} href="/settings/">
              Add your PAN number
            </Step>
            <Step done={vendor.missingDocuments.length === 0} href="/settings/#kyc">
              {vendor.missingDocuments.length === 0
                ? 'Upload KYC documents'
                : `Upload KYC documents (${vendor.missingDocuments.map(titleCase).join(', ')})`}
            </Step>
            <Step done={(bank.data ?? []).length > 0} href="/settings/#bank">
              Add a bank account for payouts
            </Step>
            <Step done={false} href="/listings/">
              Create your first listing
            </Step>
          </ol>
          <Link href="/settings/#submit">
            <Button className="mt-4" variant="accent">
              Review and submit
            </Button>
          </Link>
        </Card>
      )}
      {vendor.status === 'kyc_pending' && (
        <Card className="mb-6 bg-[#EFF3FA]">
          <p className="font-semibold text-navy">Your documents are under review.</p>
          <p className="text-sm text-muted">
            You can keep adding listings meanwhile; they go live after approval.
          </p>
        </Card>
      )}

      <div className="mb-6 grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <Stat
          label="Waiting for you"
          value={String(needsAction.length)}
          hint="Bookings to accept"
          icon={BellRing}
          tone="saffron"
        />
        <Stat
          label="Upcoming"
          value={String(upcoming.length)}
          hint="Accepted, not started"
          icon={CalendarCheck}
        />
        {showMoney && (
          <>
            <Stat
              label="Available for payout"
              value={earnings.data ? rupees(earnings.data.availableForPayoutPaise) : '—'}
              hint={
                earnings.data ? `After a ${earnings.data.settlementHoldDays}-day hold` : undefined
              }
              icon={Wallet}
              tone="gold"
            />
            <Stat
              label="Paid out so far"
              value={earnings.data ? rupees(earnings.data.paidOutPaise) : '—'}
              icon={BadgeIndianRupee}
              tone="green"
            />
          </>
        )}
      </div>

      <SalesCard vid={vid} showMoney={showMoney} />

      <Card>
        <div className="mb-3 flex items-center justify-between">
          <h2 className="font-display text-2xl font-bold text-navy">Bookings to accept</h2>
          <Link href="/orders/" className="text-sm font-semibold text-navy hover:underline">
            View all
          </Link>
        </div>
        {orders.isLoading ? (
          <Spinner />
        ) : needsAction.length === 0 ? (
          <Empty title="You're all caught up">New bookings will show up here.</Empty>
        ) : (
          <ul className="divide-y divide-line">
            {needsAction.map((o) => (
              <li key={o.id} className="flex flex-wrap items-center justify-between gap-3 py-3">
                <div>
                  <Link
                    href={`/orders/view/?id=${o.id}`}
                    className="font-semibold text-navy hover:underline"
                  >
                    {o.code}
                  </Link>{' '}
                  <span className="text-sm text-muted">
                    · {titleCase(o.type)} · {guestLabel(o)} · {istDateTime(o.serviceStartsAt)} ·{' '}
                    {rupees(o.totalPaise)}
                  </span>
                </div>
                <OrderActions order={o} vid={vid} disabled={!can('orders.manage')} />
              </li>
            ))}
          </ul>
        )}
      </Card>
    </>
  );
}

'use client';

import { useQuery } from '@tanstack/react-query';
import { useState } from 'react';
import { Tabs, useAction } from '../../../components/admin';
import {
  Badge,
  Button,
  Card,
  Empty,
  ErrorBox,
  Field,
  Input,
  Modal,
  PageHeader,
  Select,
  Spinner,
  Table,
  Textarea,
} from '../../../components/ui';
import { api, as, errorMessage } from '../../../lib/api';
import { humanize, istDateTime } from '../../../lib/format';
import { tone } from '../../../lib/status';
import type { MessageRow, TemplateRow } from '../../../lib/types';

const VIEWS = [
  ['log', 'Delivery log'],
  ['templates', 'Templates'],
] as const;
type View = (typeof VIEWS)[number][0];
const CHANNELS = ['', 'whatsapp', 'email', 'sms', 'push'] as const;
const STATUSES = ['', 'queued', 'sent', 'delivered', 'failed'] as const;

export default function Messages() {
  const [view, setView] = useState<View>('log');
  return (
    <>
      <PageHeader
        title="Messages"
        subtitle="Booking, pickup, drop and family-link messages: what was sent, when, and what failed."
      />
      <Tabs value={view} options={VIEWS} onChange={setView} />
      {view === 'log' ? <DeliveryLog /> : <Templates />}
    </>
  );
}

function DeliveryLog() {
  const [channel, setChannel] = useState('');
  const [status, setStatus] = useState('');
  const [orderId, setOrderId] = useState('');
  const q = useQuery({
    queryKey: ['admin-messages', channel, status, orderId],
    queryFn: async () =>
      as<MessageRow[]>(
        await api.GET('/v1/admin/messages', {
          params: {
            query: {
              limit: 50,
              ...(channel ? { channel } : {}),
              ...(status ? { status } : {}),
              ...(/^[0-9a-f-]{36}$/i.test(orderId) ? { orderId } : {}),
            } as never,
          },
        }),
      ),
    refetchInterval: 30_000,
  });
  const retry = useAction(
    async (id: string) => api.POST('/v1/admin/messages/{id}/retry', { params: { path: { id } } }),
    [['admin-messages']],
  );
  return (
    <>
      <Card className="mb-4 grid gap-3 md:grid-cols-3">
        <Field label="Channel">
          <Select
            value={channel}
            onChange={(e) => {
              setChannel(e.target.value);
            }}
          >
            {CHANNELS.map((c) => (
              <option key={c} value={c}>
                {c ? humanize(c) : 'All channels'}
              </option>
            ))}
          </Select>
        </Field>
        <Field label="Status">
          <Select
            value={status}
            onChange={(e) => {
              setStatus(e.target.value);
            }}
          >
            {STATUSES.map((s) => (
              <option key={s} value={s}>
                {s ? humanize(s) : 'Any status'}
              </option>
            ))}
          </Select>
        </Field>
        <Field label="Order id">
          <Input
            value={orderId}
            placeholder="Paste an order id"
            onChange={(e) => {
              setOrderId(e.target.value.trim());
            }}
          />
        </Field>
      </Card>
      <ErrorBox message={retry.error} />
      {q.isPending ? (
        <Spinner />
      ) : q.isError ? (
        <ErrorBox message={errorMessage(q.error)} />
      ) : q.data.length === 0 ? (
        <Empty title="No messages match" />
      ) : (
        <Table head={['When', 'Message', 'Channel', 'To', 'Status', '']}>
          {q.data.map((m) => (
            <tr key={m.id} className="border-t border-line align-top">
              <td className="p-3 text-xs text-muted">
                {istDateTime(m.createdAt)}
                {m.sentAt && <div>Sent {istDateTime(m.sentAt)}</div>}
              </td>
              <td className="max-w-md p-3">
                <p className="font-semibold">{m.template ? humanize(m.template) : '—'}</p>
                <p className="line-clamp-2 text-xs text-muted">{m.body}</p>
                {m.error && <p className="mt-1 text-xs text-sos">{m.error}</p>}
              </td>
              <td className="p-3">{humanize(m.channel)}</td>
              <td className="p-3 font-mono text-xs">{m.recipient ?? '—'}</td>
              <td className="p-3">
                <Badge tone={tone(m.status)}>{humanize(m.status)}</Badge>
              </td>
              <td className="p-3">
                {m.status === 'failed' && (
                  <Button variant="secondary" loading={retry.busy} onClick={() => retry.run(m.id)}>
                    Retry
                  </Button>
                )}
              </td>
            </tr>
          ))}
        </Table>
      )}
    </>
  );
}

type Draft = {
  key: string;
  channel: string;
  en: string;
  hi: string;
  whatsappTemplateName: string;
  variables: string[];
};

function Templates() {
  const [draft, setDraft] = useState<Draft | null>(null);
  const q = useQuery({
    queryKey: ['admin-templates'],
    queryFn: async () => as<TemplateRow[]>(await api.GET('/v1/admin/notification-templates')),
  });
  const save = useAction(
    async (d: Draft) =>
      api.PUT('/v1/admin/notification-templates', {
        body: {
          key: d.key,
          channel: d.channel,
          body: { en: d.en, hi: d.hi },
          ...(d.whatsappTemplateName ? { whatsappTemplateName: d.whatsappTemplateName } : {}),
        } as never,
      }),
    [['admin-templates']],
  );
  const rows = (q.data ?? []).filter((t) => t.channels.some((c) => c !== 'push' && c !== 'in_app'));
  return (
    <>
      <ErrorBox message={save.error} />
      {q.isPending ? (
        <Spinner />
      ) : q.isError ? (
        <ErrorBox message={errorMessage(q.error)} />
      ) : (
        <div className="grid gap-3 md:grid-cols-2">
          {rows.map((t) =>
            t.channels
              .filter((c) => c !== 'push' && c !== 'in_app')
              .map((c) => {
                const o = t.overrides.find((x) => x.channel === c && x.isActive);
                const body = o?.bodyI18n ?? t.builtIn.body;
                return (
                  <Card key={`${t.key}-${c}`}>
                    <div className="flex items-start justify-between gap-2">
                      <div>
                        <p className="font-bold">{humanize(t.key)}</p>
                        <p className="text-xs text-muted">
                          {humanize(c)} · {o ? 'Edited' : 'Built-in'}
                          {o?.whatsappTemplateName ? ` · WhatsApp: ${o.whatsappTemplateName}` : ''}
                        </p>
                      </div>
                      <Button
                        variant="secondary"
                        onClick={() => {
                          setDraft({
                            key: t.key,
                            channel: c,
                            en: body.en,
                            hi: body.hi ?? '',
                            whatsappTemplateName: o?.whatsappTemplateName ?? '',
                            variables: t.variables,
                          });
                        }}
                      >
                        Edit
                      </Button>
                    </div>
                    <p className="mt-2 whitespace-pre-line text-sm">{body.en}</p>
                  </Card>
                );
              }),
          )}
        </div>
      )}
      <Modal
        open={draft !== null}
        title={draft ? `${humanize(draft.key)} · ${humanize(draft.channel)}` : ''}
        onClose={() => {
          setDraft(null);
        }}
      >
        {draft && (
          <div className="grid gap-3">
            <p className="text-xs text-muted">
              Booking details fill in automatically:{' '}
              {draft.variables.map((v) => `{{${v}}}`).join(' ')}
            </p>
            <Field label="English">
              <Textarea
                rows={5}
                value={draft.en}
                onChange={(e) => {
                  setDraft({ ...draft, en: e.target.value });
                }}
              />
            </Field>
            <Field label="Hindi">
              <Textarea
                rows={5}
                value={draft.hi}
                onChange={(e) => {
                  setDraft({ ...draft, hi: e.target.value });
                }}
              />
            </Field>
            {draft.channel === 'whatsapp' && (
              <Field label="Approved WhatsApp template name">
                <Input
                  value={draft.whatsappTemplateName}
                  onChange={(e) => {
                    setDraft({ ...draft, whatsappTemplateName: e.target.value });
                  }}
                />
              </Field>
            )}
            <Button
              loading={save.busy}
              onClick={async () => {
                await save.run(draft);
                setDraft(null);
              }}
            >
              Save template
            </Button>
          </div>
        )}
      </Modal>
    </>
  );
}

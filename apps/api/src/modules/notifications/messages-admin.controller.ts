import { Controller, Get, HttpCode, Param, ParseUUIDPipe, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { type NotifChannel, type NotifStatus, type Prisma } from '@prisma/client';
import { Type } from 'class-transformer';
import { IsIn, IsInt, IsOptional, IsString, IsUUID, Max, Min } from 'class-validator';
import { AuditService } from '../../core/audit';
import { type AuthPrincipal, CurrentUser, Roles } from '../../core/auth';
import { AppException } from '../../core/http';
import { PrismaService } from '../../core/prisma';
import { NotificationsService } from './services/notifications.service';

const CHANNELS = ['push', 'in_app', 'sms', 'whatsapp', 'email'] as const;
const STATUSES = ['queued', 'sent', 'delivered', 'failed'] as const;

export class MessageLogQuery {
  @IsOptional() @IsUUID() orderId?: string;
  @IsOptional() @IsIn(CHANNELS) channel?: NotifChannel;
  @IsOptional() @IsIn(STATUSES) status?: NotifStatus;
  @IsOptional() @IsString() template?: string;
  @IsOptional() @Type(() => Number) @IsInt() @Min(1) @Max(50) limit?: number;
}

/** Delivery log for support staff: what was sent, where, when, and why it failed. */
@ApiTags('admin · notifications')
@ApiBearerAuth()
@Roles('admin')
@Controller('admin/messages')
export class MessagesAdminController {
  constructor(
    private readonly prisma: PrismaService,
    private readonly notifications: NotificationsService,
    private readonly audit: AuditService,
  ) {}

  @Get()
  @ApiOperation({ summary: 'Outbound message log (WhatsApp, SMS, email, push)' })
  async list(@Query() q: MessageLogQuery) {
    const and: Prisma.NotificationWhereInput[] = [{ channel: { not: 'in_app' } }];
    if (q.channel) and.push({ channel: q.channel });
    if (q.status) and.push({ status: q.status });
    if (q.orderId) and.push({ data: { path: ['payload', 'orderId'], equals: q.orderId } });
    if (q.template) and.push({ data: { path: ['template'], equals: q.template } });
    const rows = await this.prisma.notification.findMany({
      where: { AND: and },
      orderBy: { createdAt: 'desc' },
      take: q.limit ?? 50,
    });
    return rows.map((n) => {
      const data = (n.data ?? {}) as { template?: string; payload?: { orderId?: string } };
      return {
        id: n.id,
        channel: n.channel,
        status: n.status,
        recipient: mask(n.recipient),
        template: data.template ?? null,
        orderId: data.payload?.orderId ?? null,
        title: n.title,
        body: n.body,
        error: n.error,
        providerMessageId: n.providerMessageId,
        createdAt: n.createdAt.toISOString(),
        sentAt: n.sentAt?.toISOString() ?? null,
      };
    });
  }

  @Post(':id/retry')
  @HttpCode(204)
  @ApiOperation({ summary: 'Queue a failed message again' })
  async retry(
    @CurrentUser() u: AuthPrincipal,
    @Param('id', ParseUUIDPipe) id: string,
  ): Promise<void> {
    const n = await this.prisma.notification.findUnique({ where: { id } });
    if (!n) throw AppException.notFound('Message not found');
    if (n.status !== 'failed') throw AppException.conflict('Only failed messages can be retried');
    await this.prisma.notification.update({
      where: { id },
      data: { status: 'queued', error: null },
    });
    await this.notifications.enqueue([id], 'high');
    await this.audit.record({
      actor: u,
      action: 'notification.retry',
      entityType: 'notification',
      entityId: id,
    });
  }
}

/** Support sees enough to recognise a contact, not the whole number or address. */
function mask(r: string | null): string | null {
  if (!r) return r;
  if (r.includes('@')) return r.replace(/^(.{2}).*(@.*)$/, '$1***$2');
  return r.length > 4 ? `${'•'.repeat(r.length - 4)}${r.slice(-4)}` : r;
}

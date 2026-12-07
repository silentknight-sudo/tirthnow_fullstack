import { Injectable } from '@nestjs/common';
import { type AuthUser, type Role } from '@tirth-now/shared-types';
import { afterCursor, NEWEST_FIRST, type Page, pageSize, toPage } from '../../core/http';
import { PrismaService } from '../../core/prisma';
import { FilesFacade } from '../files';
import { type EmergencyContactResponse } from './dto/me.dto';
import { AuthService } from './services/auth.service';
import { DevicesService } from './services/devices.service';
import { EmergencyContactsService } from './services/emergency-contacts.service';
import { ProfileService } from './services/profile.service';
import { UsersService } from './services/users.service';

export interface AdminUserSummary {
  id: string;
  displayName: string | null;
  email: string | null;
  phoneE164: string | null;
  status: string;
  isGuest: boolean;
  roles: string[];
  createdAt: string;
  lastLoginAt: string | null;
}

export interface PublicProfile {
  id: string;
  displayName: string;
  avatarUrl: string | null;
}

export interface UserContact {
  id: string;
  displayName: string | null;
  phoneE164: string | null;
  email: string | null;
  preferredLang: string;
  status: string;
  notificationPrefs: Record<string, unknown>;
}

/** Public surface of the identity module for other modules (ADR-0001). */
@Injectable()
export class IdentityFacade {
  constructor(
    private readonly auth: AuthService,
    private readonly users: UsersService,
    private readonly devices: DevicesService,
    private readonly contacts: EmergencyContactsService,
    private readonly profiles: ProfileService,
    private readonly files: FilesFacade,
    private readonly prisma: PrismaService,
  ) {}

  /** Public creator/reviewer cards: name and avatar only. */
  async publicProfiles(userIds: string[]): Promise<Map<string, PublicProfile>> {
    const ids = [...new Set(userIds)];
    if (ids.length === 0) return new Map();
    const rows = await this.prisma.user.findMany({
      where: { id: { in: ids } },
      select: { id: true, status: true, profile: { select: { displayName: true, avatar: true } } },
    });
    const out = new Map<string, PublicProfile>();
    for (const r of rows) {
      const avatar = r.profile?.avatar;
      out.set(r.id, {
        id: r.id,
        displayName: r.status === 'deleted' ? 'Deleted user' : (r.profile?.displayName ?? 'Yatri'),
        avatarUrl:
          r.status !== 'deleted' && avatar?.status === 'ready'
            ? await this.files.url(avatar, 'thumb')
            : null,
      });
    }
    return out;
  }

  /** When the account was created (null if it does not exist). */
  async userCreatedAt(userId: string): Promise<Date | null> {
    const u = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { createdAt: true },
    });
    return u?.createdAt ?? null;
  }

  async userStatus(userId: string): Promise<string | null> {
    return (
      (await this.prisma.user.findUnique({ where: { id: userId }, select: { status: true } }))
        ?.status ?? null
    );
  }

  async notificationPrefs(userId: string): Promise<Record<string, unknown>> {
    return (await this.profiles.get(userId)).notificationPrefs;
  }

  /** Partial update, merged into the stored preferences. */
  async updateNotificationPrefs(
    userId: string,
    prefs: {
      aartiReminders?: boolean;
      bookingUpdates?: boolean;
      marketing?: boolean;
      defaultReminderMinutes?: number;
    },
  ): Promise<Record<string, unknown>> {
    return (await this.profiles.update(userId, { notificationPrefs: prefs })).notificationPrefs;
  }

  /** Active, non-guest users in a city segment (broadcasts). */
  async activeUserIds(filter: {
    homeCityId?: string;
    limit: number;
    afterId?: string;
  }): Promise<string[]> {
    const rows = await this.prisma.user.findMany({
      where: {
        status: 'active',
        isGuest: false,
        ...(filter.homeCityId ? { profile: { homeCityId: filter.homeCityId } } : {}),
        ...(filter.afterId ? { id: { gt: filter.afterId } } : {}),
      },
      select: { id: true },
      orderBy: { id: 'asc' },
      take: filter.limit,
    });
    return rows.map((r) => r.id);
  }

  getAuthUser(userId: string): Promise<AuthUser> {
    return this.auth.me(userId);
  }

  async getContacts(userIds: string[]): Promise<UserContact[]> {
    if (userIds.length === 0) return [];
    const rows = await this.prisma.user.findMany({
      where: { id: { in: userIds } },
      include: { profile: true },
    });
    return rows.map((u) => ({
      id: u.id,
      displayName: u.profile?.displayName ?? null,
      phoneE164: u.phoneE164,
      email: u.email,
      preferredLang: u.profile?.preferredLang ?? 'en',
      status: u.status,
      notificationPrefs:
        typeof u.profile?.notificationPrefs === 'object' &&
        u.profile.notificationPrefs !== null &&
        !Array.isArray(u.profile.notificationPrefs)
          ? (u.profile.notificationPrefs as Record<string, unknown>)
          : {},
    }));
  }

  /** App users with these phone numbers (to push SOS alerts to contacts who use the app). */
  async findUserIdsByPhones(phones: string[]): Promise<Map<string, string>> {
    if (phones.length === 0) return new Map();
    const rows = await this.prisma.user.findMany({
      where: { phoneE164: { in: phones }, status: 'active' },
      select: { id: true, phoneE164: true },
    });
    return new Map(rows.flatMap((r) => (r.phoneE164 ? [[r.phoneE164, r.id] as const] : [])));
  }

  emergencyContacts(userId: string): Promise<EmergencyContactResponse[]> {
    return this.contacts.list(userId);
  }

  pushTokens(userIds: string[]): Promise<{ userId: string; deviceId: string; token: string }[]> {
    return this.devices.pushTokens(userIds);
  }

  forgetPushToken(token: string): Promise<void> {
    return this.devices.forgetToken(token);
  }

  /** Grant a vendor-scoped role (vendor onboarding, staff invites). */
  async grantVendorRole(
    userId: string,
    role: 'vendor_owner' | 'vendor_staff',
    vendorId: string,
  ): Promise<void> {
    await this.users.grantRole(this.prisma, userId, role, vendorId);
  }

  async revokeVendorRole(
    userId: string,
    role: 'vendor_owner' | 'vendor_staff',
    vendorId: string,
  ): Promise<void> {
    await this.prisma.userRole.deleteMany({ where: { userId, vendorId, role: { key: role } } });
  }

  async findUserByEmailOrPhone(identifier: {
    email?: string;
    phoneE164?: string;
  }): Promise<{ id: string } | null> {
    if (identifier.email) {
      return this.prisma.user.findFirst({
        where: { email: identifier.email.toLowerCase(), status: 'active' },
        select: { id: true },
      });
    }
    if (identifier.phoneE164) {
      return this.prisma.user.findFirst({
        where: { phoneE164: identifier.phoneE164, status: 'active' },
        select: { id: true },
      });
    }
    return null;
  }

  /** Admin user search: phone/email/name fragment, role and status filters, newest first. */
  async searchUsers(q: {
    q?: string;
    role?: Role;
    status?: 'active' | 'suspended' | 'deleted';
    cursor?: string;
    limit?: number;
  }): Promise<Page<AdminUserSummary>> {
    const limit = pageSize(q.limit);
    const text = q.q?.trim();
    const rows = await this.prisma.user.findMany({
      where: {
        ...(q.status ? { status: q.status } : {}),
        ...(q.role ? { roles: { some: { role: { key: q.role } } } } : {}),
        ...(text
          ? {
              OR: [
                { email: { contains: text.toLowerCase() } },
                { phoneE164: { contains: text.replace(/[^\d+]/g, '') || text } },
                { profile: { displayName: { contains: text, mode: 'insensitive' as const } } },
              ],
            }
          : {}),
        ...afterCursor(q.cursor),
      },
      include: {
        profile: { select: { displayName: true } },
        roles: { select: { vendorId: true, role: { select: { key: true } } } },
      },
      orderBy: NEWEST_FIRST,
      take: limit + 1,
    });
    return toPage(rows, limit, (u) => ({
      id: u.id,
      displayName: u.profile?.displayName ?? null,
      email: u.email,
      phoneE164: u.phoneE164,
      status: u.status,
      isGuest: u.isGuest,
      roles: u.roles.map((r) => (r.vendorId ? `${r.role.key}:${r.vendorId}` : r.role.key)),
      createdAt: u.createdAt.toISOString(),
      lastLoginAt: u.lastLoginAt?.toISOString() ?? null,
    }));
  }

  async userExists(userId: string): Promise<boolean> {
    return (await this.prisma.user.count({ where: { id: userId } })) === 1;
  }

  /** Platform roles (admin, super_admin); vendor roles are managed by the vendors module. */
  async grantPlatformRole(userId: string, role: 'admin' | 'super_admin'): Promise<void> {
    await this.users.grantRole(this.prisma, userId, role, null);
  }

  async revokePlatformRole(userId: string, role: 'admin' | 'super_admin'): Promise<void> {
    await this.prisma.userRole.deleteMany({
      where: { userId, vendorId: null, role: { key: role } },
    });
    await this.prisma.refreshToken.updateMany({
      where: { userId, revokedAt: null },
      data: { revokedAt: new Date() },
    });
  }

  async countPlatformRole(role: 'admin' | 'super_admin'): Promise<number> {
    return this.prisma.userRole.count({
      where: { vendorId: null, role: { key: role }, user: { status: 'active' } },
    });
  }

  /** KPI counts for a period. Active = signed in or refreshed a session in the period. */
  async userCounts(
    from: Date,
    to: Date,
  ): Promise<{ total: number; newUsers: number; activeUsers: number; guests: number }> {
    const [total, newUsers, active, guests] = await Promise.all([
      this.prisma.user.count({ where: { status: { not: 'deleted' } } }),
      this.prisma.user.count({ where: { createdAt: { gte: from, lt: to } } }),
      this.prisma.refreshToken.findMany({
        where: { createdAt: { gte: from, lt: to } },
        distinct: ['userId'],
        select: { userId: true },
      }),
      this.prisma.user.count({ where: { isGuest: true, createdAt: { gte: from, lt: to } } }),
    ]);
    return { total, newUsers, activeUsers: active.length, guests };
  }

  /** Admin: change account status; suspension revokes every session immediately. */
  async setStatus(userId: string, status: 'active' | 'suspended'): Promise<void> {
    await this.prisma.$transaction(async (tx) => {
      await tx.user.update({ where: { id: userId }, data: { status } });
      if (status === 'suspended') {
        await tx.refreshToken.updateMany({
          where: { userId, revokedAt: null },
          data: { revokedAt: new Date() },
        });
      }
    });
  }
}

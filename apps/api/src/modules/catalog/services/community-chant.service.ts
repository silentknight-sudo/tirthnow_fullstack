import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../../core/prisma';

/** Chants the whole community is counting towards, each with a shared goal. */
export const COMMUNITY_CHANTS = ['radhe', 'ram'] as const;
export type CommunityChantKey = (typeof COMMUNITY_CHANTS)[number];
export const COMMUNITY_GOAL = 1_000_000;

@Injectable()
export class CommunityChantService {
  constructor(private readonly prisma: PrismaService) {}

  async totals(): Promise<{ key: CommunityChantKey; total: number; goal: number }[]> {
    const rows = await this.prisma.communityChant.findMany();
    const byKey = new Map(rows.map((r) => [r.key, Number(r.total)]));
    return COMMUNITY_CHANTS.map((key) => ({
      key,
      total: byKey.get(key) ?? 0,
      goal: COMMUNITY_GOAL,
    }));
  }

  async add(key: CommunityChantKey, count: number): Promise<number> {
    const row = await this.prisma.communityChant.upsert({
      where: { key },
      create: { key, total: count },
      update: { total: { increment: count } },
    });
    return Number(row.total);
  }
}

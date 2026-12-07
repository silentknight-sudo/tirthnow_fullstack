import { Inject, Injectable } from '@nestjs/common';
import { Prisma, type RewardKind } from '@prisma/client';
import { randomInt } from 'node:crypto';
import { type AuthPrincipal } from '../../../core/auth';
import { APP_CONFIG, type AppConfig } from '../../../core/config';
import { AppException } from '../../../core/http';
import { PrismaService } from '../../../core/prisma';
import { IdentityFacade } from '../../identity';
import { type RewardSummaryResponse } from '../dto/rewards.dto';

type Tx = Prisma.TransactionClient;

/** Local (India) calendar day, used for one check-in per day. */
export function istDay(d: Date): string {
  return new Date(d.getTime() + 330 * 60_000).toISOString().slice(0, 10);
}

const CODE_CHARS = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

/**
 * TirthNow coins: welcome bonus, daily check-in (with a 7-day streak bonus) and referrals.
 * Every credit is a row in reward_transactions, unique per (user, kind, ref), so a reward
 * is never given twice even under retries.
 */
@Injectable()
export class RewardsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly identity: IdentityFacade,
    @Inject(APP_CONFIG) private readonly config: AppConfig,
  ) {}

  private get rules(): AppConfig['rewards'] {
    return this.config.rewards;
  }

  /** Creates the wallet on first use and gives the welcome bonus to registered users. */
  private async ensureAccount(user: AuthPrincipal): Promise<void> {
    const existing = await this.prisma.rewardAccount.findUnique({ where: { userId: user.userId } });
    if (!existing) {
      for (let attempt = 0; attempt < 5; attempt++) {
        const code = Array.from({ length: 7 }, () => CODE_CHARS[randomInt(CODE_CHARS.length)]).join(
          '',
        );
        try {
          await this.prisma.rewardAccount.create({
            data: { userId: user.userId, referralCode: code },
          });
          break;
        } catch (e) {
          if (!(e instanceof Prisma.PrismaClientKnownRequestError && e.code === 'P2002')) throw e;
          if (await this.prisma.rewardAccount.findUnique({ where: { userId: user.userId } })) break;
        }
      }
    }
    if (!user.isGuest && this.rules.signupCoins > 0) {
      await this.prisma.$transaction((tx) =>
        this.credit(
          tx,
          user.userId,
          'signup_bonus',
          this.rules.signupCoins,
          'welcome',
          'Welcome bonus',
        ),
      );
    }
  }

  /** Adds coins once per (user, kind, ref). Returns false when already given. */
  private async credit(
    tx: Tx,
    userId: string,
    kind: RewardKind,
    coins: number,
    ref: string,
    note: string,
  ): Promise<boolean> {
    const done = await tx.rewardTransaction.findUnique({
      where: { userId_kind_ref: { userId, kind, ref } },
    });
    if (done) return false;
    await tx.rewardTransaction.create({ data: { userId, kind, coins, ref, note } });
    await tx.rewardAccount.update({ where: { userId }, data: { balance: { increment: coins } } });
    return true;
  }

  async summary(user: AuthPrincipal): Promise<RewardSummaryResponse> {
    await this.ensureAccount(user);
    const [acc, txs, referral, invited] = await Promise.all([
      this.prisma.rewardAccount.findUniqueOrThrow({ where: { userId: user.userId } }),
      this.prisma.rewardTransaction.findMany({
        where: { userId: user.userId },
        orderBy: { createdAt: 'desc' },
        take: 50,
      }),
      this.prisma.referral.findUnique({ where: { inviteeUserId: user.userId } }),
      this.prisma.referral.count({ where: { inviterUserId: user.userId } }),
    ]);
    const today = istDay(new Date());
    const createdAt = await this.identity.userCreatedAt(user.userId);
    const windowOpen =
      !user.isGuest &&
      !referral &&
      createdAt !== null &&
      Date.now() - createdAt.getTime() < this.rules.referralWindowDays * 86_400_000;
    const yesterday = istDay(new Date(Date.now() - 86_400_000));
    return {
      balance: acc.balance,
      referralCode: acc.referralCode,
      checkedInToday: acc.lastCheckIn === today,
      streak: acc.lastCheckIn === today || acc.lastCheckIn === yesterday ? acc.streak : 0,
      canApplyReferral: windowOpen,
      invitedCount: invited,
      rules: {
        signupCoins: this.rules.signupCoins,
        dailyCoins: this.rules.dailyCoins,
        streakBonusCoins: this.rules.streakBonusCoins,
        referrerCoins: this.rules.referrerCoins,
        refereeCoins: this.rules.refereeCoins,
        referralWindowDays: this.rules.referralWindowDays,
      },
      transactions: txs.map((t) => ({
        id: t.id,
        kind: t.kind,
        coins: t.coins,
        note: t.note,
        createdAt: t.createdAt.toISOString(),
      })),
    };
  }

  /** Once per India day; every 7th day in a row adds the streak bonus. */
  async checkIn(user: AuthPrincipal): Promise<RewardSummaryResponse> {
    await this.ensureAccount(user);
    const today = istDay(new Date());
    const yesterday = istDay(new Date(Date.now() - 86_400_000));
    await this.prisma.$transaction(async (tx) => {
      const acc = await tx.rewardAccount.findUniqueOrThrow({ where: { userId: user.userId } });
      if (acc.lastCheckIn === today) throw AppException.conflict('Already checked in today');
      const streak = acc.lastCheckIn === yesterday ? acc.streak + 1 : 1;
      await tx.rewardAccount.update({
        where: { userId: user.userId },
        data: { lastCheckIn: today, streak },
      });
      await this.credit(
        tx,
        user.userId,
        'daily_checkin',
        this.rules.dailyCoins,
        today,
        'Daily check-in',
      );
      if (streak % 7 === 0 && this.rules.streakBonusCoins > 0) {
        await this.credit(
          tx,
          user.userId,
          'daily_checkin',
          this.rules.streakBonusCoins,
          `${today}:streak`,
          `${streak}-day streak bonus`,
        );
      }
    });
    return this.summary(user);
  }

  /** A new user enters a friend's code within the referral window; both get coins. */
  async applyReferral(user: AuthPrincipal, rawCode: string): Promise<RewardSummaryResponse> {
    await this.ensureAccount(user);
    const code = rawCode.trim().toUpperCase();
    const inviter = await this.prisma.rewardAccount.findUnique({ where: { referralCode: code } });
    if (!inviter) throw AppException.badRequest('This referral code is not valid');
    if (inviter.userId === user.userId)
      throw AppException.badRequest('You cannot use your own code');
    const s = await this.summary(user);
    if (!s.canApplyReferral) {
      throw AppException.conflict(
        `Referral codes can be used once, within ${this.rules.referralWindowDays} days of sign-up`,
      );
    }
    await this.prisma.$transaction(async (tx) => {
      await tx.referral.create({
        data: { inviteeUserId: user.userId, inviterUserId: inviter.userId },
      });
      await this.credit(
        tx,
        user.userId,
        'referral_invitee',
        this.rules.refereeCoins,
        inviter.userId,
        'Joined with a referral code',
      );
      await this.credit(
        tx,
        inviter.userId,
        'referral_inviter',
        this.rules.referrerCoins,
        user.userId,
        'A friend joined with your code',
      );
    });
    return this.summary(user);
  }
}

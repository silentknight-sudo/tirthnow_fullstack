import { Inject, Injectable } from '@nestjs/common';
import { type Prisma } from '@prisma/client';
import { APP_CONFIG, type AppConfig } from '../../core/config';

type Tx = Prisma.TransactionClient;

/** What other modules may do with the coins wallet. */
@Injectable()
export class RewardsFacade {
  constructor(@Inject(APP_CONFIG) private readonly config: AppConfig) {}

  /**
   * Spends up to `maxPaise` worth of the user's coins on an order, inside the order's
   * transaction. Returns the discount in paise (0 when the wallet is empty).
   */
  async redeemForOrder(
    tx: Tx,
    userId: string,
    orderRef: string,
    maxPaise: number,
  ): Promise<number> {
    const value = this.config.rewards.coinValuePaise;
    const acc = await tx.rewardAccount.findUnique({ where: { userId } });
    if (!acc || acc.balance <= 0 || maxPaise < value) return 0;
    const coins = Math.min(acc.balance, Math.floor(maxPaise / value));
    // Conditional decrement: a concurrent spend cannot take the balance below zero.
    const res = await tx.rewardAccount.updateMany({
      where: { userId, balance: { gte: coins } },
      data: { balance: { decrement: coins } },
    });
    if (res.count === 0) return 0;
    await tx.rewardTransaction.create({
      data: { userId, kind: 'redeem', coins: -coins, ref: orderRef, note: 'Used at checkout' },
    });
    return coins * value;
  }

  /** Gives back the coins spent on an order (cancelled or expired). Safe to call twice. */
  async returnForOrder(tx: Tx, userId: string, orderRef: string): Promise<number> {
    const spent = await tx.rewardTransaction.findUnique({
      where: { userId_kind_ref: { userId, kind: 'redeem', ref: orderRef } },
    });
    if (!spent || spent.coins >= 0) return 0;
    const back = await tx.rewardTransaction.findUnique({
      where: { userId_kind_ref: { userId, kind: 'adjust', ref: orderRef } },
    });
    if (back) return 0;
    await tx.rewardTransaction.create({
      data: {
        userId,
        kind: 'adjust',
        coins: -spent.coins,
        ref: orderRef,
        note: 'Order cancelled, coins returned',
      },
    });
    await tx.rewardAccount.update({
      where: { userId },
      data: { balance: { increment: -spent.coins } },
    });
    return -spent.coins;
  }
}

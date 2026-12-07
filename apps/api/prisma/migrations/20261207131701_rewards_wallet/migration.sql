-- CreateEnum
CREATE TYPE "reward_kind" AS ENUM ('signup_bonus', 'daily_checkin', 'referral_inviter', 'referral_invitee', 'redeem', 'adjust');

-- CreateTable
CREATE TABLE "reward_accounts" (
    "user_id" UUID NOT NULL,
    "balance" INTEGER NOT NULL DEFAULT 0,
    "referral_code" TEXT NOT NULL,
    "streak" INTEGER NOT NULL DEFAULT 0,
    "last_check_in" TEXT,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "reward_accounts_pkey" PRIMARY KEY ("user_id")
);

-- CreateTable
CREATE TABLE "reward_transactions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID NOT NULL,
    "kind" "reward_kind" NOT NULL,
    "coins" INTEGER NOT NULL,
    "ref" TEXT NOT NULL,
    "note" TEXT,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "reward_transactions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "referrals" (
    "invitee_user_id" UUID NOT NULL,
    "inviter_user_id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "referrals_pkey" PRIMARY KEY ("invitee_user_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "reward_accounts_referral_code_key" ON "reward_accounts"("referral_code");

-- CreateIndex
CREATE INDEX "reward_transactions_user_id_created_at_idx" ON "reward_transactions"("user_id", "created_at");

-- CreateIndex
CREATE UNIQUE INDEX "reward_transactions_user_id_kind_ref_key" ON "reward_transactions"("user_id", "kind", "ref");

-- CreateIndex
CREATE INDEX "referrals_inviter_user_id_idx" ON "referrals"("inviter_user_id");

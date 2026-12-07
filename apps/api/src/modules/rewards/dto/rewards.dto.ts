import { ApiProperty } from '@nestjs/swagger';
import { IsString, Length, Matches } from 'class-validator';

export class RewardRulesResponse {
  @ApiProperty() signupCoins!: number;
  @ApiProperty() dailyCoins!: number;
  @ApiProperty() streakBonusCoins!: number;
  @ApiProperty() referrerCoins!: number;
  @ApiProperty() refereeCoins!: number;
  @ApiProperty() referralWindowDays!: number;
}

export class RewardTransactionResponse {
  @ApiProperty({ format: 'uuid' }) id!: string;
  @ApiProperty({
    enum: [
      'signup_bonus',
      'daily_checkin',
      'referral_inviter',
      'referral_invitee',
      'redeem',
      'adjust',
    ],
  })
  kind!: string;
  @ApiProperty({ description: 'Positive = earned, negative = spent' }) coins!: number;
  @ApiProperty({ type: String, nullable: true }) note!: string | null;
  @ApiProperty({ format: 'date-time' }) createdAt!: string;
}

export class RewardSummaryResponse {
  @ApiProperty() balance!: number;
  @ApiProperty() referralCode!: string;
  @ApiProperty() checkedInToday!: boolean;
  @ApiProperty({ description: 'Days in a row with a check-in' }) streak!: number;
  @ApiProperty({ description: "True while a new user may still enter a friend's code" })
  canApplyReferral!: boolean;
  @ApiProperty() invitedCount!: number;
  @ApiProperty({ type: RewardRulesResponse }) rules!: RewardRulesResponse;
  @ApiProperty({ type: [RewardTransactionResponse] }) transactions!: RewardTransactionResponse[];
}

export class ApplyReferralDto {
  @ApiProperty({ example: 'RADHE7K' })
  @IsString()
  @Length(4, 12)
  @Matches(/^[A-Za-z0-9]+$/)
  code!: string;
}

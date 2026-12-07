import { Body, Controller, Get, HttpCode, Post } from '@nestjs/common';
import { ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import { type AuthPrincipal, CurrentUser, NoGuests } from '../../../core/auth';
import { ApplyReferralDto, RewardSummaryResponse } from '../dto/rewards.dto';
import { RewardsService } from '../services/rewards.service';

@ApiTags('rewards')
@Controller('rewards')
export class RewardsController {
  constructor(private readonly rewards: RewardsService) {}

  @Get('me')
  @ApiOperation({ summary: 'Coin wallet: balance, referral code, check-in state and history' })
  @ApiOkResponse({ type: RewardSummaryResponse })
  me(@CurrentUser() user: AuthPrincipal): Promise<RewardSummaryResponse> {
    return this.rewards.summary(user);
  }

  @Post('check-in')
  @NoGuests()
  @HttpCode(200)
  @ApiOperation({ summary: 'Daily check-in (once per India day, streak bonus every 7 days)' })
  @ApiOkResponse({ type: RewardSummaryResponse })
  checkIn(@CurrentUser() user: AuthPrincipal): Promise<RewardSummaryResponse> {
    return this.rewards.checkIn(user);
  }

  @Post('referral')
  @NoGuests()
  @HttpCode(200)
  @ApiOperation({ summary: "Apply a friend's referral code (new users only)" })
  @ApiOkResponse({ type: RewardSummaryResponse })
  applyReferral(
    @CurrentUser() user: AuthPrincipal,
    @Body() dto: ApplyReferralDto,
  ): Promise<RewardSummaryResponse> {
    return this.rewards.applyReferral(user, dto.code);
  }
}

import { Module } from '@nestjs/common';
import { IdentityModule } from '../identity';
import { RewardsController } from './controllers/rewards.controller';
import { RewardsFacade } from './rewards.facade';
import { RewardsService } from './services/rewards.service';

/** TirthNow coins wallet: welcome bonus, daily check-in, referrals and checkout redemption. */
@Module({
  imports: [IdentityModule],
  controllers: [RewardsController],
  providers: [RewardsService, RewardsFacade],
  exports: [RewardsFacade],
})
export class RewardsModule {}

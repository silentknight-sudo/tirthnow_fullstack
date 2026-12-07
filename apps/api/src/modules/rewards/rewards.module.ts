import { Module } from '@nestjs/common';
import { IdentityModule } from '../identity';
import { RewardsController } from './controllers/rewards.controller';
import { RewardsService } from './services/rewards.service';

/** TirthNow coins wallet: welcome bonus, daily check-in and referrals. */
@Module({
  imports: [IdentityModule],
  controllers: [RewardsController],
  providers: [RewardsService],
})
export class RewardsModule {}

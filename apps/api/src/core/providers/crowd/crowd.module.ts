import { Module } from '@nestjs/common';
import { APP_CONFIG, type AppConfig } from '../../config';
import { BestTimeCrowdAdapter } from './besttime.adapter';
import { CROWD_PROVIDER } from './crowd.provider';
import { MockCrowdAdapter } from './mock.adapter';

@Module({
  providers: [
    {
      provide: CROWD_PROVIDER,
      inject: [APP_CONFIG],
      useFactory: (config: AppConfig) =>
        config.crowd.provider === 'besttime'
          ? new BestTimeCrowdAdapter(config)
          : new MockCrowdAdapter(),
    },
  ],
  exports: [CROWD_PROVIDER],
})
export class CrowdProviderModule {}

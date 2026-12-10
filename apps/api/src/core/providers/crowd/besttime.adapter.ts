import { Inject, Injectable } from '@nestjs/common';
import { APP_CONFIG, type AppConfig } from '../../config';
import { callWithPolicy } from '../call-policy';
import { readJsonOrThrow } from '../http-error';
import { type CrowdProvider, type CrowdReading, type CrowdVenue } from './crowd.provider';

interface LiveResponse {
  status?: string;
  analysis?: {
    venue_live_busyness?: number;
    venue_live_busyness_available?: boolean;
    venue_forecasted_busyness?: number;
    venue_forecast_busyness_available?: boolean;
  };
}

/**
 * BestTime.app live foot traffic (built on Google Maps popular times; Google
 * offers no official busyness API). Live when Google has it, else this hour's forecast.
 */
@Injectable()
export class BestTimeCrowdAdapter implements CrowdProvider {
  readonly name = 'besttime';
  private readonly apiKey: string;

  constructor(@Inject(APP_CONFIG) config: AppConfig) {
    if (!config.crowd.bestTimeApiKey) throw new Error('BESTTIME_API_KEY_PRIVATE is not configured');
    this.apiKey = config.crowd.bestTimeApiKey;
  }

  async reading(venue: CrowdVenue): Promise<CrowdReading | null> {
    const qs = new URLSearchParams({
      api_key_private: this.apiKey,
      venue_name: venue.name,
      venue_address: venue.address ?? `${venue.lat},${venue.lng}`,
    });
    const body = await callWithPolicy(
      'besttime',
      async () =>
        readJsonOrThrow<LiveResponse>(
          'besttime',
          await fetch(`https://besttime.app/api/v1/forecasts/live?${qs.toString()}`, {
            method: 'POST',
          }),
        ),
      { timeoutMs: 8_000, retries: 1 },
    );
    const a = body.analysis;
    if (!a) return null;
    if (a.venue_live_busyness_available && typeof a.venue_live_busyness === 'number')
      return { busyPercent: a.venue_live_busyness, live: true };
    if (a.venue_forecast_busyness_available && typeof a.venue_forecasted_busyness === 'number')
      return { busyPercent: a.venue_forecasted_busyness, live: false };
    return null;
  }
}

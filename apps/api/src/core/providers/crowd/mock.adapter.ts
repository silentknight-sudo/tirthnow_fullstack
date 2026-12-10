import { Injectable } from '@nestjs/common';
import { istMinutesOfDay } from '../../time';
import { type CrowdProvider, type CrowdReading, type CrowdVenue } from './crowd.provider';

/** Typical temple day in Braj: mangla and shringar in the morning, a lull, sandhya aarti peak. */
const HOURLY = [
  5, 5, 5, 5, 15, 45, 70, 80, 75, 65, 55, 45, 30, 20, 25, 35, 55, 75, 95, 100, 80, 50, 25, 10,
];

/** Deterministic popular-times curve scaled by the temple's usual crowd. */
@Injectable()
export class MockCrowdAdapter implements CrowdProvider {
  readonly name = 'mock';

  reading(venue: CrowdVenue, now = new Date()): Promise<CrowdReading | null> {
    const minutes = istMinutesOfDay(now);
    const hour = Math.floor(minutes / 60);
    const next = (hour + 1) % 24;
    const frac = (minutes % 60) / 60;
    const curve = (HOURLY[hour] ?? 0) * (1 - frac) + (HOURLY[next] ?? 0) * frac;
    let h = 0;
    for (const ch of venue.id) h = (h * 31 + ch.charCodeAt(0)) | 0;
    const wobble = (Math.abs(h + hour) % 11) - 5;
    const scale = 0.45 + Math.min(4, Math.max(0, venue.baseline)) * 0.14;
    const busyPercent = Math.round(Math.min(100, Math.max(0, curve * scale + wobble)));
    return Promise.resolve({ busyPercent, live: false });
  }
}

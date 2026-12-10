export interface CrowdVenue {
  /** Stable id used for caching (temple id). */
  id: string;
  name: string;
  address: string | null;
  lat: number;
  lng: number;
  /** Admin-set usual crowd (0 = quiet … 4 = very busy); the mock builds on it. */
  baseline: number;
}

export interface CrowdReading {
  /** 0–100, relative to the venue's own busiest hour (Google popular-times scale). */
  busyPercent: number;
  /** true = live reading for this hour; false = forecast for this hour. */
  live: boolean;
}

/** Foot-traffic per venue. BestTime (Google popular-times data) or a mock. */
export interface CrowdProvider {
  readonly name: string;
  reading(venue: CrowdVenue, now?: Date): Promise<CrowdReading | null>;
}

export const CROWD_PROVIDER = Symbol('CROWD_PROVIDER');

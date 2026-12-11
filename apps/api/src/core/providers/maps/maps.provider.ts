import { type LatLng } from '../../geo';

export interface RouteResult {
  distanceM: number;
  durationS: number;
  /** Encoded polyline when the provider returns one. */
  polyline: string | null;
}

export interface PlaceSuggestion {
  placeId: string;
  title: string;
  subtitle: string;
}

export interface PlaceDetails {
  placeId: string;
  name: string;
  address: string;
  lat: number;
  lng: number;
}

/** Google Maps today; Mapbox can implement the same interface. */
export interface MapsProvider {
  route(origin: LatLng, destination: LatLng, mode?: 'drive' | 'walk'): Promise<RouteResult>;
  /** Address / place search as the user types (biased to `near`, India only). */
  autocomplete(query: string, near?: LatLng): Promise<PlaceSuggestion[]>;
  place(placeId: string): Promise<PlaceDetails>;
  /** Human address for a map point (pickup pin). */
  reverse(point: LatLng): Promise<string>;
}

export const MAPS_PROVIDER = Symbol('MAPS_PROVIDER');

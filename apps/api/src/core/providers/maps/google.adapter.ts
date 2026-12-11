import { Inject, Injectable } from '@nestjs/common';
import { APP_CONFIG, type AppConfig } from '../../config';
import { type LatLng } from '../../geo';
import { callWithPolicy } from '../call-policy';
import {
  type MapsProvider,
  type PlaceDetails,
  type PlaceSuggestion,
  type RouteResult,
} from './maps.provider';

interface ComputeRoutesResponse {
  routes?: {
    distanceMeters?: number;
    duration?: string;
    polyline?: { encodedPolyline?: string };
  }[];
}

class HttpError extends Error {
  constructor(
    public readonly status: number,
    message: string,
  ) {
    super(message);
  }
}

/** Google Routes API (computeRoutes). */
@Injectable()
export class GoogleMapsAdapter implements MapsProvider {
  private readonly apiKey: string;

  constructor(@Inject(APP_CONFIG) config: AppConfig) {
    if (!config.maps.googleApiKey) throw new Error('GOOGLE_MAPS_API_KEY is not configured');
    this.apiKey = config.maps.googleApiKey;
  }

  async route(
    origin: LatLng,
    destination: LatLng,
    mode: 'drive' | 'walk' = 'drive',
  ): Promise<RouteResult> {
    const point = (p: LatLng) => ({ location: { latLng: { latitude: p.lat, longitude: p.lng } } });
    const body = await callWithPolicy('google-routes', async () => {
      const res = await fetch('https://routes.googleapis.com/directions/v2:computeRoutes', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': this.apiKey,
          'X-Goog-FieldMask':
            'routes.distanceMeters,routes.duration,routes.polyline.encodedPolyline',
        },
        body: JSON.stringify({
          origin: point(origin),
          destination: point(destination),
          travelMode: mode === 'walk' ? 'WALK' : 'DRIVE',
          ...(mode === 'drive' ? { routingPreference: 'TRAFFIC_AWARE' } : {}),
        }),
      });
      if (!res.ok) throw new HttpError(res.status, `Routes API ${res.status}`);
      return (await res.json()) as ComputeRoutesResponse;
    });
    const r = body.routes?.[0];
    if (!r?.distanceMeters || !r.duration) throw new Error('No route found');
    return {
      distanceM: r.distanceMeters,
      durationS: Number.parseInt(r.duration, 10),
      polyline: r.polyline?.encodedPolyline ?? null,
    };
  }

  async autocomplete(query: string, near?: LatLng): Promise<PlaceSuggestion[]> {
    const body = await callWithPolicy('google-places', async () => {
      const res = await fetch('https://places.googleapis.com/v1/places:autocomplete', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', 'X-Goog-Api-Key': this.apiKey },
        body: JSON.stringify({
          input: query,
          includedRegionCodes: ['in'],
          languageCode: 'en',
          ...(near
            ? {
                locationBias: {
                  circle: { center: { latitude: near.lat, longitude: near.lng }, radius: 50000 },
                },
              }
            : {}),
        }),
      });
      if (!res.ok) throw new HttpError(res.status, `Places autocomplete ${res.status}`);
      return (await res.json()) as {
        suggestions?: {
          placePrediction?: {
            placeId?: string;
            structuredFormat?: { mainText?: { text?: string }; secondaryText?: { text?: string } };
            text?: { text?: string };
          };
        }[];
      };
    });
    return (body.suggestions ?? []).flatMap((s) => {
      const p = s.placePrediction;
      if (!p?.placeId) return [];
      return [
        {
          placeId: p.placeId,
          title: p.structuredFormat?.mainText?.text ?? p.text?.text ?? '',
          subtitle: p.structuredFormat?.secondaryText?.text ?? '',
        },
      ];
    });
  }

  async place(placeId: string): Promise<PlaceDetails> {
    const body = await callWithPolicy('google-places', async () => {
      const res = await fetch(
        `https://places.googleapis.com/v1/places/${encodeURIComponent(placeId)}`,
        {
          headers: {
            'X-Goog-Api-Key': this.apiKey,
            'X-Goog-FieldMask': 'id,displayName,formattedAddress,location',
          },
        },
      );
      if (!res.ok) throw new HttpError(res.status, `Place details ${res.status}`);
      return (await res.json()) as {
        displayName?: { text?: string };
        formattedAddress?: string;
        location?: { latitude?: number; longitude?: number };
      };
    });
    const lat = body.location?.latitude;
    const lng = body.location?.longitude;
    if (lat === undefined || lng === undefined) throw new Error('Place has no location');
    return {
      placeId,
      name: body.displayName?.text ?? body.formattedAddress ?? '',
      address: body.formattedAddress ?? '',
      lat,
      lng,
    };
  }

  async reverse(point: LatLng): Promise<string> {
    const body = await callWithPolicy('google-geocode', async () => {
      const res = await fetch(
        `https://maps.googleapis.com/maps/api/geocode/json?latlng=${String(point.lat)},${String(point.lng)}&key=${encodeURIComponent(this.apiKey)}`,
      );
      if (!res.ok) throw new HttpError(res.status, `Geocoding ${res.status}`);
      return (await res.json()) as { results?: { formatted_address?: string }[] };
    });
    return body.results?.[0]?.formatted_address ?? '';
  }
}

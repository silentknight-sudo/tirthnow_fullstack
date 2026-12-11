import { Injectable } from '@nestjs/common';
import { haversineKm, type LatLng } from '../../geo';
import {
  type MapsProvider,
  type PlaceDetails,
  type PlaceSuggestion,
  type RouteResult,
} from './maps.provider';

/** Well-known Braj places so search works without a Google key. */
const PLACES: PlaceDetails[] = [
  ['banke-bihari', 'Banke Bihari Temple', 'Bihari Pura, Vrindavan', 27.5806, 77.7006],
  ['prem-mandir', 'Prem Mandir', 'Chhatikara Road, Vrindavan', 27.5714, 77.6719],
  ['iskcon-vrindavan', 'ISKCON Vrindavan', 'Raman Reti, Vrindavan', 27.5726, 77.6807],
  ['radha-raman', 'Radha Raman Temple', 'Seva Kunj, Vrindavan', 27.5809, 77.6978],
  ['nidhivan', 'Nidhivan', 'Gopeshwar Road, Vrindavan', 27.5823, 77.6993],
  ['keshi-ghat', 'Keshi Ghat', 'Yamuna bank, Vrindavan', 27.5839, 77.6969],
  ['janmabhoomi', 'Shri Krishna Janmabhoomi', 'Deeg Gate, Mathura', 27.5047, 77.6697],
  ['dwarkadhish', 'Dwarkadhish Temple', 'Vishram Ghat Road, Mathura', 27.5017, 77.6865],
  ['vishram-ghat', 'Vishram Ghat', 'Mathura', 27.5005, 77.6889],
  [
    'mathura-junction',
    'Mathura Junction Railway Station',
    'Station Road, Mathura',
    27.4808,
    77.6773,
  ],
  ['mathura-bus-stand', 'Mathura New Bus Stand', 'Mathura', 27.4925, 77.6604],
  ['govardhan', 'Govardhan Parikrama (Daan Ghati)', 'Govardhan', 27.4972, 77.4669],
  ['barsana', 'Radha Rani Temple, Barsana', 'Barsana', 27.6496, 77.3772],
  ['nandgaon', 'Nand Bhawan, Nandgaon', 'Nandgaon', 27.7146, 77.3854],
  ['gokul', 'Gokul', 'Gokul, Mathura', 27.4392, 77.7207],
  ['agra-airport', 'Agra Airport', 'Kheria, Agra', 27.1558, 77.9609],
].map(([key, name, address, lat, lng]) => ({
  placeId: `mock:${String(key)}`,
  name: String(name),
  address: String(address),
  lat: Number(lat),
  lng: Number(lng),
}));

/** Straight-line distance × 1.3 road factor at 25 km/h driving (5 km/h walking). */
@Injectable()
export class MockMapsAdapter implements MapsProvider {
  route(
    origin: LatLng,
    destination: LatLng,
    mode: 'drive' | 'walk' = 'drive',
  ): Promise<RouteResult> {
    const distanceM = Math.round(haversineKm(origin, destination) * 1.3 * 1000);
    const speedMs = (mode === 'walk' ? 5 : 25) / 3.6;
    return Promise.resolve({
      distanceM,
      durationS: Math.round(distanceM / speedMs),
      polyline: null,
    });
  }

  autocomplete(query: string, near?: LatLng): Promise<PlaceSuggestion[]> {
    const q = query.trim().toLowerCase();
    const hits = PLACES.filter(
      (p) => p.name.toLowerCase().includes(q) || p.address.toLowerCase().includes(q),
    );
    if (near) hits.sort((a, b) => haversineKm(near, a) - haversineKm(near, b));
    return Promise.resolve(
      hits.slice(0, 8).map((p) => ({ placeId: p.placeId, title: p.name, subtitle: p.address })),
    );
  }

  place(placeId: string): Promise<PlaceDetails> {
    const p = PLACES.find((x) => x.placeId === placeId);
    if (!p) return Promise.reject(new Error('Unknown place'));
    return Promise.resolve(p);
  }

  reverse(point: LatLng): Promise<string> {
    const nearest = [...PLACES].sort((a, b) => haversineKm(point, a) - haversineKm(point, b))[0];
    return Promise.resolve(nearest ? `Near ${nearest.name}, ${nearest.address}` : '');
  }
}

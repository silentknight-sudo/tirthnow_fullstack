import { type Prisma } from '@prisma/client';
import { type Policy } from '../cancellation';

/** Typed view over orders.details (a JSON snapshot written at creation). */
export interface OrderDetails {
  cityId?: string | null;
  vendorName?: string;
  cancellationPolicy?: Policy;
  subStatus?: string | null;
  vendorAcceptedAt?: string | null;
  hotel?: {
    hotelId: string;
    hotelName: string;
    roomTypeId: string;
    roomTypeName: string;
    checkIn: string;
    checkOut: string;
    nights: string[];
    rooms: number;
    guests: number;
    guestName?: string;
    guestPhone?: string;
    specialRequests?: string;
    address: string;
  };
  cab?: {
    vehicleClass: string;
    pickup: { lat: number; lng: number; address?: string };
    drop: { lat: number; lng: number; address?: string };
    pickupAt: string;
    distanceM: number;
    durationS: number;
    fixedRoute: boolean;
    passengers?: number;
    /** 4 digits the passenger reads to the driver to start the ride. */
    rideOtp?: string;
    vehicle?: {
      id: string;
      registrationNo: string;
      model: string | null;
      driverName: string | null;
      driverPhoneE164: string | null;
      driverUserId: string | null;
    };
  };
  food?: { restaurantId: string; restaurantName: string; mode: string; notes?: string };
  product?: {
    storeName: string;
    mode: 'delivery' | 'pickup';
    lines: { productId: string; quantity: number }[];
    address?: { name: string; phoneE164: string; line1: string; city: string; pincode: string };
    notes?: string;
  };
  /** 'v2' = base + GST + platform fee (ADR-0021); absent on older orders. */
  pricing?: 'v2';
  couponCode?: string | null;
  /** Wallet coins spent on this order (their value is already taken off the platform fee). */
  coinsDiscountPaise?: number;
  experience?: {
    experienceId: string;
    title: string;
    slotId: string;
    startsAt: string;
    seats: number;
    kind?: string;
    mode?: 'at_home' | 'at_temple' | 'online';
    address?: string;
    notes?: string;
    /** Sankalp Seva: category and the partner's mantra at booking time. */
    sankalp?: {
      category: string;
      mantra?: { name: string; mantraText: string; japCount: number; panditName: string | null };
    };
  };
}

export function readDetails(value: Prisma.JsonValue): OrderDetails {
  return typeof value === 'object' && value !== null && !Array.isArray(value) ? value : {};
}

export function toJson(details: OrderDetails): Prisma.InputJsonObject {
  return JSON.parse(JSON.stringify(details)) as Prisma.InputJsonObject;
}

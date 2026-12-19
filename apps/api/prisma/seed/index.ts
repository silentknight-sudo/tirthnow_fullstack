/**
 * Local development seed. Idempotent: every row has a deterministic id, so re-running
 * updates in place. Refuses to run against production.
 *
 *   pnpm db:seed
 */
import { createHash } from 'node:crypto';
import path from 'node:path';
import { Prisma, PrismaClient, type RoleKey, type VehicleClass } from '@prisma/client';
import argon2 from 'argon2';
import { config as loadEnv } from 'dotenv';
import { BRIJYA_PRODUCTS } from './brijya-catalogue';
import { type AartiSeed, CITIES, POIS, TEMPLES } from './catalog-data';
import { GUIDE_DETAILS, GUIDE_FACTS, GUIDE_TEMPLES } from './mathura-guide';
import { COMMON_PROHIBITED, TEMPLE_FACTS } from './temple-facts';

loadEnv({ path: path.resolve(__dirname, '../../../../.env'), quiet: true });

const prisma = new PrismaClient();

/** Deterministic UUID (v5-shaped) from a stable key. */
export function sid(key: string): string {
  const h = createHash('sha1').update(`tirth-now:${key}`).digest('hex');
  const variant = ((parseInt(h.slice(16, 18), 16) & 0x3f) | 0x80).toString(16);
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-5${h.slice(13, 16)}-${variant}${h.slice(18, 20)}-${h.slice(20, 32)}`;
}

/** Wall-clock time for a Postgres `time` column. */
const timeOf = (hhmm: string): Date => {
  const [h, m] = hhmm.split(':').map(Number) as [number, number];
  return new Date(Date.UTC(1970, 0, 1, h, m));
};

function templeFacts(slug: string): Prisma.InputJsonValue | typeof Prisma.DbNull {
  const f = GUIDE_FACTS[slug] ?? TEMPLE_FACTS[slug];
  if (!f) return Prisma.DbNull;
  const prohibited = f.prohibited ?? COMMON_PROHIBITED;
  const lang = (i: 0 | 1) => ({
    built: f.built[i],
    famousFor: f.famous[i],
    highlights: f.highlights.map((h) => h[i]),
    visitorsPerYear: f.visitors?.[i] ?? null,
    prohibited: prohibited.map((p) => p[i]),
  });
  return { en: lang(0), hi: lang(1) };
}

const i18n = (en: string, hi?: string): Prisma.InputJsonValue => (hi ? { en, hi } : { en });

const utcMidnight = (offsetDays: number): Date => {
  const d = new Date();
  return new Date(Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate() + offsetDays));
};

const ARGON = { type: argon2.argon2id, memoryCost: 19_456, timeCost: 2, parallelism: 1 } as const;

async function seedCatalog(): Promise<void> {
  for (const [i, c] of CITIES.entries()) {
    const data = { slug: c.slug, nameI18n: i18n(c.en, c.hi), lat: c.lat, lng: c.lng, sortOrder: i };
    await prisma.city.upsert({
      where: { id: sid(`city:${c.slug}`) },
      create: { id: sid(`city:${c.slug}`), ...data },
      update: data,
    });
  }

  for (const t of [...TEMPLES, ...GUIDE_TEMPLES]) {
    const id = sid(`temple:${t.slug}`);
    const g = GUIDE_DETAILS[t.slug];
    const data = {
      cityId: sid(`city:${t.city}`),
      slug: t.slug,
      nameI18n: i18n(t.en, t.hi),
      descriptionI18n: g ? i18n(...g.description) : i18n(t.description),
      ...(g ? { historyI18n: i18n(...g.history), address: g.address } : {}),
      lat: t.lat,
      lng: t.lng,
      tags: t.tags,
      crowdLevel: t.crowd ?? 0,
      openingHours: { note: 'Darshan between aarti times; temple closes for afternoon rest.' },
      dressCodeI18n: i18n(
        'Modest clothing; leather items may not be allowed inside.',
        'शालीन वस्त्र; चमड़े की वस्तुएँ अंदर ले जाना वर्जित हो सकता है।',
      ),
      factsI18n: templeFacts(t.slug),
    };
    await prisma.temple.upsert({ where: { id }, create: { id, ...data }, update: data });
    await seedAarti(id, t.slug, t.aarti);
  }

  for (const p of POIS) {
    const id = sid(`poi:${p.key}`);
    const data = {
      cityId: sid(`city:${p.city}`),
      category: p.category,
      nameI18n: i18n(p.en, p.hi),
      lat: p.lat,
      lng: p.lng,
      is24x7: p.is24x7 ?? false,
      isEmergency: p.isEmergency ?? false,
    };
    await prisma.poi.upsert({ where: { id }, create: { id, ...data }, update: data });
  }

  const routeId = sid('route:goverdhan-parikrama');
  const route = {
    slug: 'goverdhan-parikrama',
    nameI18n: i18n('Goverdhan Parikrama', 'गोवर्धन परिक्रमा'),
    descriptionI18n: i18n(
      'The 21 km barefoot circumambulation of Giriraj ji, usually begun at Daan Ghati.',
    ),
    distanceM: 21_000,
    estDurationMin: 360,
    difficulty: 'moderate',
  };
  await prisma.parikramaRoute.upsert({
    where: { id: routeId },
    create: { id: routeId, ...route },
    update: route,
  });
  const stops = ['daan-ghati-temple', 'radha-kund', 'mukharvind-jatipura', 'haridev-ji-temple'];
  for (const [seq, slug] of stops.entries()) {
    const stop = { templeId: sid(`temple:${slug}`) };
    await prisma.parikramaRouteStop.upsert({
      where: { routeId_seq: { routeId, seq } },
      create: { routeId, seq, ...stop },
      update: stop,
    });
  }
}

async function seedAarti(templeId: string, slug: string, list: AartiSeed[]): Promise<void> {
  const ids = list.map((_, i) => sid(`aarti:${slug}:${i}`));
  await prisma.aartiSchedule.deleteMany({ where: { templeId, id: { notIn: ids } } });
  for (const [i, [kind, en, hi, time, season]] of list.entries()) {
    const data = {
      templeId,
      kind,
      nameI18n: i18n(en, hi),
      localTime: timeOf(time),
      durationMin: kind === 'shayan' || kind === 'mangla' ? 20 : 15,
      season: season ?? 'all',
      // Indicative season windows; real dates shift with the Hindu calendar.
      validFrom: null,
      validTo: null,
    };
    const id = ids[i] as string;
    await prisma.aartiSchedule.upsert({ where: { id }, create: { id, ...data }, update: data });
  }
}

async function upsertPortalUser(opts: {
  key: string;
  email: string;
  password: string;
  displayName: string;
  phone?: string;
  roles: { key: RoleKey; vendorId?: string }[];
}): Promise<string> {
  const id = sid(`user:${opts.key}`);
  const passwordHash = await argon2.hash(opts.password, ARGON);
  const data = {
    email: opts.email,
    passwordHash,
    phoneE164: opts.phone ?? null,
    status: 'active' as const,
  };
  await prisma.user.upsert({ where: { id }, create: { id, ...data }, update: data });
  await prisma.userProfile.upsert({
    where: { userId: id },
    create: { userId: id, displayName: opts.displayName },
    update: { displayName: opts.displayName },
  });
  await grantRoles(id, opts.roles);
  return id;
}

async function grantRoles(
  userId: string,
  roles: { key: RoleKey; vendorId?: string }[],
): Promise<void> {
  for (const r of roles) {
    const role = await prisma.role.findUniqueOrThrow({ where: { key: r.key } });
    const vendorId = r.vendorId ?? null;
    const exists = await prisma.userRole.findFirst({
      where: { userId, roleId: role.id, vendorId },
    });
    if (!exists) await prisma.userRole.create({ data: { userId, roleId: role.id, vendorId } });
  }
}

async function upsertVendor(
  key: string,
  data: Omit<Prisma.VendorUncheckedCreateInput, 'id'>,
): Promise<string> {
  const id = sid(`vendor:${key}`);
  await prisma.vendor.upsert({ where: { id }, create: { id, ...data }, update: data });
  return id;
}

async function seedHotelVendor(adminId: string, password: string): Promise<void> {
  const ownerId = await upsertPortalUser({
    key: 'hotel-owner',
    email: 'hotel.owner@tirthnow.local',
    password,
    displayName: 'Radhika Sharma',
    roles: [{ key: 'user' }],
  });
  const vendorId = await upsertVendor('radha-residency', {
    ownerUserId: ownerId,
    type: 'hotel',
    legalName: 'Shri Radha Hospitality Pvt Ltd',
    displayName: 'Shri Radha Residency',
    gstin: '09ABCDE1234F1Z5',
    cityId: sid('city:vrindavan'),
    status: 'active',
    approvedAt: new Date(),
    approvedById: adminId,
  });
  await grantRoles(ownerId, [{ key: 'vendor_owner', vendorId }]);

  const hotels = [
    {
      key: 'radha-residency-vrindavan',
      city: 'vrindavan',
      en: 'Shri Radha Residency',
      hi: 'श्री राधा रेजीडेंसी',
      lat: 27.5734,
      lng: 77.6812,
      address: 'Raman Reti Marg, near ISKCON, Vrindavan',
      stars: 3,
      amenities: ['wifi', 'ac', 'satvik-kitchen', 'parking', 'temple-shuttle'],
    },
    {
      key: 'yamuna-view-mathura',
      city: 'mathura',
      en: 'Yamuna View Guest House',
      hi: 'यमुना व्यू गेस्ट हाउस',
      lat: 27.5079,
      lng: 77.6849,
      address: 'Near Vishram Ghat, Mathura',
      stars: 2,
      amenities: ['wifi', 'ac', 'river-view'],
    },
  ];
  const roomTypes = [
    {
      key: 'standard',
      en: 'Standard Room',
      hi: 'स्टैंडर्ड रूम',
      guests: 2,
      price: 1_800_00,
      rooms: 10,
    },
    { key: 'deluxe', en: 'Deluxe Room', hi: 'डीलक्स रूम', guests: 3, price: 2_900_00, rooms: 6 },
    { key: 'family', en: 'Family Suite', hi: 'फैमिली सुइट', guests: 5, price: 4_500_00, rooms: 2 },
  ];
  for (const h of hotels) {
    const hotelId = sid(`hotel:${h.key}`);
    const data = {
      vendorId,
      cityId: sid(`city:${h.city}`),
      nameI18n: i18n(h.en, h.hi),
      descriptionI18n: i18n('Clean, family-friendly stay a short walk from the main temples.'),
      lat: h.lat,
      lng: h.lng,
      address: h.address,
      starRating: h.stars,
      amenities: h.amenities,
      checkinTime: timeOf('12:00'),
      checkoutTime: timeOf('11:00'),
      cancellationPolicy: { freeUntilHoursBefore: 48, penaltyPctAfter: 50, noShowPct: 100 },
      isPublished: true,
    };
    await prisma.hotel.upsert({
      where: { id: hotelId },
      create: { id: hotelId, ...data },
      update: data,
    });

    for (const rt of roomTypes) {
      const roomTypeId = sid(`room-type:${h.key}:${rt.key}`);
      const rtData = {
        hotelId,
        nameI18n: i18n(rt.en, rt.hi),
        maxGuests: rt.guests,
        basePricePaise: rt.price,
        totalRooms: rt.rooms,
        amenities: ['ac', 'hot-water'],
      };
      await prisma.roomType.upsert({
        where: { id: roomTypeId },
        create: { id: roomTypeId, ...rtData },
        update: rtData,
      });
      // 60 nights of date-level inventory; weekends +20%.
      await prisma.roomInventory.createMany({
        skipDuplicates: true,
        data: Array.from({ length: 60 }, (_, d) => {
          const stayDate = utcMidnight(d);
          const weekend = [0, 6].includes(stayDate.getUTCDay());
          return {
            roomTypeId,
            stayDate,
            total: rt.rooms,
            available: rt.rooms,
            pricePaise: weekend ? Math.round((rt.price * 12) / 10) : rt.price,
          };
        }),
      });
    }
  }
}

/** A dharamshala (listed under Stay, separately from hotels) and a Temple Store vendor. */
async function seedDharamshalaAndStore(adminId: string, password: string): Promise<void> {
  const trustOwner = await upsertPortalUser({
    key: 'dharamshala-owner',
    email: 'dharamshala.owner@tirthnow.local',
    password,
    displayName: 'Shri Radha Seva Trust',
    roles: [{ key: 'user' }],
  });
  const trustId = await upsertVendor('radha-seva-dharamshala', {
    ownerUserId: trustOwner,
    type: 'dharamshala',
    legalName: 'Shri Radha Seva Trust',
    displayName: 'Radha Seva Dharamshala',
    cityId: sid('city:vrindavan'),
    status: 'active',
    approvedAt: new Date(),
    approvedById: adminId,
  });
  await grantRoles(trustOwner, [{ key: 'vendor_owner', vendorId: trustId }]);
  const dharamshalas = [
    {
      key: 'radha-seva',
      en: 'Radha Seva Dharamshala',
      hi: 'राधा सेवा धर्मशाला',
      lat: 27.5812,
      lng: 77.6975,
      address: 'Parikrama Marg, near Banke Bihari, Vrindavan',
      price: 600_00,
    },
    {
      key: 'govardhan-ashram',
      en: 'Giriraj Ashram Dharamshala',
      hi: 'गिरिराज आश्रम धर्मशाला',
      lat: 27.4982,
      lng: 77.4637,
      address: 'Daan Ghati Road, Govardhan',
      price: 450_00,
    },
  ];
  for (const d of dharamshalas) {
    const hotelId = sid(`hotel:${d.key}`);
    const data = {
      vendorId: trustId,
      cityId: sid(`city:${d.key === 'govardhan-ashram' ? 'goverdhan' : 'vrindavan'}`),
      nameI18n: i18n(d.en, d.hi),
      descriptionI18n: i18n('Simple, clean rooms run by a temple trust. Satvik bhojan available.'),
      lat: d.lat,
      lng: d.lng,
      address: d.address,
      starRating: null,
      kind: 'dharamshala' as const,
      amenities: ['satvik-kitchen', 'hot-water', 'temple-nearby'],
      checkinTime: timeOf('10:00'),
      checkoutTime: timeOf('09:00'),
      cancellationPolicy: { freeUntilHoursBefore: 24, penaltyPctAfter: 25, noShowPct: 50 },
      isPublished: true,
    };
    await prisma.hotel.upsert({
      where: { id: hotelId },
      create: { id: hotelId, ...data },
      update: data,
    });
    const roomTypeId = sid(`room-type:${d.key}:family`);
    const rt = {
      hotelId,
      nameI18n: i18n('Family Room', 'फैमिली रूम'),
      maxGuests: 4,
      basePricePaise: d.price,
      totalRooms: 12,
      amenities: ['fan', 'hot-water'],
    };
    await prisma.roomType.upsert({
      where: { id: roomTypeId },
      create: { id: roomTypeId, ...rt },
      update: rt,
    });
    await prisma.roomInventory.createMany({
      skipDuplicates: true,
      data: Array.from({ length: 60 }, (_, n) => ({
        roomTypeId,
        stayDate: utcMidnight(n),
        total: 12,
        available: 12,
        pricePaise: d.price,
      })),
    });
  }

  const storeOwner = await upsertPortalUser({
    key: 'store-owner',
    email: 'store.owner@tirthnow.local',
    password,
    displayName: 'Gopal Agarwal',
    phone: '+919876500077',
    roles: [{ key: 'user' }],
  });
  const storeId = await upsertVendor('braj-pooja-bhandar', {
    ownerUserId: storeOwner,
    type: 'store',
    legalName: 'Braj Pooja Bhandar',
    displayName: 'Braj Pooja Bhandar',
    cityId: sid('city:vrindavan'),
    status: 'active',
    approvedAt: new Date(),
    approvedById: adminId,
  });
  await grantRoles(storeOwner, [{ key: 'vendor_owner', vendorId: storeId }]);
  const products = [
    {
      key: 'thali',
      name: 'Brass pooja thali set',
      category: 'puja_utensils',
      subcategory: 'ritual_vessels',
      price: 450_00,
      mrp: 599_00,
      stock: 40,
      img: 'thali',
      desc: 'Brass thali with diya, bell, kalash, roli dish and agarbatti stand.',
    },
    {
      key: 'diya',
      name: 'Pure ghee diya (pack of 12)',
      category: 'puja_samagri',
      subcategory: 'diya_lighting',
      price: 120_00,
      mrp: 150_00,
      stock: 120,
      img: 'diya',
      desc: 'Ready-to-light cotton wick diyas in pure cow ghee.',
    },
    {
      key: 'agarbatti',
      name: 'Vrindavan chandan agarbatti',
      category: 'puja_samagri',
      subcategory: 'incense_fragrance',
      price: 80_00,
      mrp: 99_00,
      stock: 200,
      img: 'agarbatti',
      desc: 'Hand-rolled sandalwood incense, 100 sticks.',
    },
    {
      key: 'garland',
      name: 'Fresh marigold & rose garland',
      category: 'flowers_garland',
      subcategory: 'garlands_decor',
      price: 60_00,
      mrp: null,
      stock: 60,
      img: 'garland',
      desc: 'Made fresh every morning for Thakur ji. Pickup near Banke Bihari.',
    },
    {
      key: 'prasad',
      name: 'Banke Bihari peda prasad (500 g)',
      category: 'prasad_bhog',
      subcategory: 'braj_sweets',
      price: 250_00,
      mrp: null,
      stock: 80,
      img: 'prasad',
      desc: 'Mathura peda prepared in pure khoya and desi ghee.',
    },
    {
      key: 'poshak',
      name: 'Laddu Gopal poshak (size 3)',
      category: 'krishna_shringar',
      subcategory: 'poshak_vastra',
      price: 350_00,
      mrp: 450_00,
      stock: 25,
      img: 'poshak',
      desc: 'Silk poshak with mukut and bansuri, handmade in Vrindavan.',
    },
    {
      key: 'mala',
      name: 'Tulsi kanthi mala (108 beads)',
      category: 'mala_beads',
      subcategory: 'mala_types',
      price: 150_00,
      mrp: 199_00,
      stock: 90,
      img: 'mala',
      desc: 'Original Vrindavan tulsi japa mala with bag.',
    },
    {
      key: 'kumkum',
      name: 'Roli, chandan & haldi set',
      category: 'puja_samagri',
      subcategory: 'tilak_powders',
      price: 90_00,
      mrp: 120_00,
      stock: 150,
      img: 'kumkum',
      desc: 'Kumkum, chandan and haldi for tilak and pooja.',
    },
  ];
  for (const p of products) {
    const id = sid(`product:${p.key}`);
    const data = {
      vendorId: storeId,
      cityId: sid('city:vrindavan'),
      name: p.name,
      description: p.desc,
      category: p.category,
      subcategory: p.subcategory,
      pricePaise: p.price,
      mrpPaise: p.mrp,
      stock: p.stock,
      imageUrls: [`/demo-media/products/${p.img}.jpg`],
      isPublished: true,
    };
    await prisma.product.upsert({ where: { id }, create: { id, ...data }, update: data });
  }
  const couponId = sid('coupon:radhe10');
  const coupon = {
    vendorId: storeId,
    code: 'RADHE10',
    kind: 'percent' as const,
    percentBps: 1000,
    minOrderPaise: 300_00,
    maxDiscountPaise: 150_00,
  };
  await prisma.coupon.upsert({
    where: { id: couponId },
    create: { id: couponId, ...coupon },
    update: coupon,
  });
  if (DEMO_CONTENT) await seedBrijya(password, adminId);
  else await hideBrijya();
  if (DEMO_CONTENT) await seedChadhava(password, adminId);
}

/**
 * Chadhava seva: offerings a sample seva partner places at the chosen temple on the
 * pilgrim's behalf (temple + sankalp name travel in the order notes). Demo vendor.
 */
async function seedChadhava(password: string, adminId: string): Promise<void> {
  const owner = await upsertPortalUser({
    key: 'chadhava-owner',
    email: 'chadhava.owner@tirthnow.local',
    password,
    displayName: 'Braj Chadhava Seva',
    phone: '+919876500055',
    roles: [{ key: 'user' }],
  });
  const vendorId = await upsertVendor('chadhava-seva', {
    ownerUserId: owner,
    type: 'store',
    legalName: 'Braj Chadhava Seva',
    displayName: 'Braj Chadhava Seva',
    cityId: sid('city:vrindavan'),
    status: 'active',
    approvedAt: new Date(),
    approvedById: adminId,
  });
  await grantRoles(owner, [{ key: 'vendor_owner', vendorId }]);
  // [key, name, subcategory, pricePaise, mrpPaise, description]
  const items: [string, string, string, number, number | null, string][] = [
    [
      'marigold-mala',
      'Genda phool mala',
      'phool_mala',
      5100,
      null,
      'Fresh marigold garland offered at the sanctum with your name in the sankalp.',
    ],
    [
      'rose-mala',
      'Gulab phool mala',
      'phool_mala',
      10100,
      12100,
      'Fragrant rose garland offered to Thakur Ji.',
    ],
    [
      'tulsi-mala',
      'Tulsi dal & mala',
      'phool_mala',
      3100,
      null,
      'Tulsi leaves and a tulsi garland, dear to Shri Krishna.',
    ],
    [
      'makhan-mishri',
      'Makhan mishri bhog',
      'bhog_prasad',
      11100,
      null,
      "Thakur Ji's favourite bhog, offered during the aarti.",
    ],
    [
      'peda-bhog',
      'Mathura peda bhog (500 g)',
      'bhog_prasad',
      25100,
      30100,
      'Pure-khoya Mathura peda offered as bhog; prasad shared with sevaks.',
    ],
    [
      'laddoo-bhog',
      'Besan laddoo bhog (1 kg)',
      'bhog_prasad',
      45100,
      null,
      'Desi-ghee besan laddoo bhog; prasad distributed at the temple.',
    ],
    [
      'chunri',
      'Radha Rani chunri',
      'chunri_shringar',
      21100,
      25100,
      'Red-gold gota chunri offered to Shri Radha Rani.',
    ],
    [
      'shringar-set',
      'Shringar seva set',
      'chunri_shringar',
      51100,
      60100,
      'Chunri, ittar, bangles and flowers for the deity shringar.',
    ],
    [
      'deep-11',
      '11 ghee diya deep daan',
      'deep_daan',
      5100,
      null,
      'Eleven pure-ghee diyas lit at the temple in your name.',
    ],
    [
      'akhand-jyoti',
      'Akhand jyoti (1 day)',
      'deep_daan',
      21100,
      null,
      'A ghee lamp kept burning for a full day.',
    ],
    [
      'full-thali',
      'Sampoorna chadhava thali',
      'seva_combo',
      110100,
      125100,
      'Garland, chunri, bhog, 11 diyas and tulsi: the complete offering.',
    ],
    [
      'gau-seva',
      'Gau seva (feed 11 cows)',
      'seva_combo',
      25100,
      null,
      'Green fodder and gur for eleven cows at a Braj gaushala.',
    ],
    [
      'annadaan',
      'Annadaan (feed 21 sadhus)',
      'seva_combo',
      110100,
      null,
      'A sattvik meal served to twenty-one sadhus and pilgrims.',
    ],
  ];
  for (const [key, name, subcategory, price, mrp, description] of items) {
    const id = sid(`product:chadhava:${key}`);
    const data = {
      vendorId,
      cityId: sid('city:vrindavan'),
      name,
      description,
      category: 'chadhava',
      subcategory,
      unit: 'seva',
      pricePaise: price,
      mrpPaise: mrp,
      stock: 999,
      imageUrls: [] as string[],
      isPublished: true,
    };
    await prisma.product.upsert({ where: { id }, create: { id, ...data }, update: data });
  }
}

/** Brijya, Vrindavan: the partner's full poshak and murti catalogue (prisma/seed/brijya-catalogue.ts). */
async function seedBrijya(password: string, adminId: string): Promise<void> {
  const owner = await upsertPortalUser({
    key: 'brijya-owner',
    email: 'brijya.owner@tirthnow.local',
    password,
    displayName: 'Brijya Vrindavan',
    phone: '+919876500066',
    roles: [{ key: 'user' }],
  });
  const vendorId = await upsertVendor('brijya', {
    ownerUserId: owner,
    type: 'store',
    legalName: 'Brijya',
    displayName: 'Brijya — Thakur Ji Poshak',
    cityId: sid('city:vrindavan'),
    status: 'active',
    approvedAt: new Date(),
    approvedById: adminId,
  });
  await grantRoles(owner, [{ key: 'vendor_owner', vendorId }]);
  const rupees = (p: number): string => `₹${(p / 100).toLocaleString('en-IN')}`;
  for (const [
    i,
    [name, category, subcategory, price, priceMax, mrp],
  ] of BRIJYA_PRODUCTS.entries()) {
    const n = String(i + 1).padStart(3, '0');
    const id = sid(`product:brijya:${n}`);
    const data = {
      vendorId,
      cityId: sid('city:vrindavan'),
      name,
      description: priceMax
        ? `Price shown is for the smallest size; larger sizes go up to ${rupees(priceMax)}. Made in Vrindavan.`
        : 'Made in Vrindavan.',
      category,
      subcategory,
      pricePaise: price,
      mrpPaise: mrp && mrp > price ? mrp : null,
      stock: 20,
      imageUrls: [`/demo-media/products/brijya/b${n}.jpg`],
      isPublished: true,
    };
    await prisma.product.upsert({ where: { id }, create: { id, ...data }, update: data });
  }
}

async function seedTransportAndFoodVendor(adminId: string, password: string): Promise<void> {
  const ownerId = await upsertPortalUser({
    key: 'cab-owner',
    email: 'cabs.owner@tirthnow.local',
    password,
    displayName: 'Mohan Lal Yadav',
    phone: '+919876500011',
    roles: [{ key: 'user' }],
  });
  const vendorId = await upsertVendor('braj-yatra', {
    ownerUserId: ownerId,
    type: 'cab',
    legalName: 'Braj Yatra Services LLP',
    displayName: 'Braj Yatra Cabs',
    cityId: sid('city:mathura'),
    status: 'active',
    approvedAt: new Date(),
    approvedById: adminId,
  });
  await grantRoles(ownerId, [{ key: 'vendor_owner', vendorId }]);

  const vehicles: {
    reg: string;
    cls: VehicleClass;
    model: string;
    seats: number;
    driver: string;
  }[] = [
    { reg: 'UP85AT1001', cls: 'sedan', model: 'Maruti Dzire', seats: 4, driver: 'Ramesh Kumar' },
    {
      reg: 'UP85AT2002',
      cls: 'suv',
      model: 'Toyota Innova Crysta',
      seats: 7,
      driver: 'Suresh Singh',
    },
    { reg: 'UP85ER3003', cls: 'e_rickshaw', model: 'Mahindra Treo', seats: 4, driver: 'Gopal Das' },
    { reg: 'UP85AR4004', cls: 'auto', model: 'Bajaj RE Compact', seats: 3, driver: 'Kishan Lal' },
    { reg: 'UP85BK5005', cls: 'bike', model: 'Honda Shine', seats: 1, driver: 'Raju Yadav' },
  ];
  for (const v of vehicles) {
    const id = sid(`vehicle:${v.reg}`);
    const data = {
      vendorId,
      class: v.cls,
      registrationNo: v.reg,
      model: v.model,
      seats: v.seats,
      driverName: v.driver,
    };
    await prisma.vehicle.upsert({ where: { id }, create: { id, ...data }, update: data });
  }

  const fares: { cls: VehicleClass; base: number; km: number; min: number; floor: number }[] = [
    { cls: 'e_rickshaw', base: 20_00, km: 10_00, min: 0, floor: 30_00 },
    { cls: 'bike', base: 15_00, km: 6_00, min: 0, floor: 25_00 },
    { cls: 'auto', base: 25_00, km: 11_00, min: 0, floor: 40_00 },
    { cls: 'sedan', base: 100_00, km: 14_00, min: 1_00, floor: 250_00 },
    { cls: 'suv', base: 150_00, km: 19_00, min: 1_50, floor: 400_00 },
  ];
  for (const f of fares) {
    const data = {
      vendorId,
      class: f.cls,
      baseFarePaise: f.base,
      perKmPaise: f.km,
      perMinPaise: f.min,
      minFarePaise: f.floor,
      nightSurchargePct: 25,
      fixedRoutes:
        f.cls === 'e_rickshaw' || f.cls === 'bike' || f.cls === 'auto'
          ? []
          : [{ from: 'mathura', to: 'vrindavan', farePaise: f.cls === 'sedan' ? 450_00 : 700_00 }],
    };
    await prisma.cabFare.upsert({
      where: { vendorId_class: { vendorId, class: f.cls } },
      create: data,
      update: data,
    });
  }

  // Food and the boat ride are separate demo partners, so each shows its own name.
  const foodOwnerId = await upsertPortalUser({
    key: 'food-owner',
    email: 'food.owner@tirthnow.local',
    password,
    displayName: 'Shyam Sundar Goswami',
    phone: '+919876500022',
    roles: [{ key: 'user' }],
  });
  const foodVendorId = await upsertVendor('braj-bhojanalaya', {
    ownerUserId: foodOwnerId,
    type: 'restaurant',
    legalName: 'Braj Bhojanalaya',
    displayName: 'Braj Bhojanalaya',
    cityId: sid('city:vrindavan'),
    status: 'active',
    approvedAt: new Date(),
    approvedById: adminId,
  });
  await grantRoles(foodOwnerId, [{ key: 'vendor_owner', vendorId: foodVendorId }]);
  const boatOwnerId = await upsertPortalUser({
    key: 'boat-owner',
    email: 'boat.owner@tirthnow.local',
    password,
    displayName: 'Kanhaiya Nishad',
    phone: '+919876500033',
    roles: [{ key: 'user' }],
  });
  const boatVendorId = await upsertVendor('keshi-ghat-nauka', {
    ownerUserId: boatOwnerId,
    type: 'experience',
    legalName: 'Keshi Ghat Nauka Vihar',
    displayName: 'Keshi Ghat Nauka Vihar',
    cityId: sid('city:vrindavan'),
    status: 'active',
    approvedAt: new Date(),
    approvedById: adminId,
  });
  await grantRoles(boatOwnerId, [{ key: 'vendor_owner', vendorId: boatVendorId }]);

  const restaurantId = sid('restaurant:braj-bhojanalaya');
  const restaurant = {
    vendorId: foodVendorId,
    cityId: sid('city:vrindavan'),
    nameI18n: i18n('Braj Bhojanalaya', 'ब्रज भोजनालय'),
    lat: 27.5801,
    lng: 77.6979,
    address: 'Vidyapeeth Chauraha, Vrindavan',
    isPureVeg: true,
    isSatvik: true,
    openingHours: { daily: [['07:00', '22:30']] },
    externalLinks: { zomato: null, swiggy: null },
    acceptsOrders: true,
    isPublished: true,
  };
  await prisma.restaurant.upsert({
    where: { id: restaurantId },
    create: { id: restaurantId, ...restaurant },
    update: restaurant,
  });
  // Last column = photo in assets/demo-reels/food/<key>.jpg (served at /demo-media/food/).
  const menu: [string, string, string, number, boolean, string][] = [
    ['thali', 'Braj Satvik Thali', 'ब्रज सात्विक थाली', 220_00, true, 'satvik-thali'],
    ['thali', 'Mini Thali', 'मिनी थाली', 140_00, true, 'mini-thali'],
    ['breakfast', 'Kachori Sabzi (2 pc)', 'कचौड़ी सब्ज़ी', 60_00, false, 'kachori'],
    ['breakfast', 'Poha', 'पोहा', 50_00, true, 'poha'],
    ['sweets', 'Mathura Peda (250 g)', 'मथुरा पेड़ा', 150_00, true, 'peda'],
    ['sweets', 'Rabri (bowl)', 'रबड़ी', 80_00, true, 'rabri'],
    ['drinks', 'Lassi', 'लस्सी', 60_00, true, 'lassi'],
    ['drinks', 'Masala Chai', 'मसाला चाय', 25_00, true, 'masala-chai'],
  ];
  for (const [i, [category, en, hi, price, jain, photo]] of menu.entries()) {
    const id = sid(`menu:braj-bhojanalaya:${i}`);
    const mediaId = sid(`media:food:${photo}`);
    const media = {
      kind: 'image' as const,
      storageKey: `demo-reels/food/${photo}.jpg`,
      mimeType: 'image/jpeg',
      width: 600,
      height: 600,
      status: 'ready' as const,
    };
    await prisma.mediaAsset.upsert({
      where: { id: mediaId },
      create: { id: mediaId, ...media },
      update: media,
    });
    const data = {
      restaurantId,
      category,
      nameI18n: i18n(en, hi),
      pricePaise: price,
      isJain: jain,
      mediaId,
    };
    await prisma.menuItem.upsert({ where: { id }, create: { id, ...data }, update: data });
  }

  const experienceId = sid('experience:yamuna-boat-ride');
  const experience = {
    vendorId: boatVendorId,
    cityId: sid('city:vrindavan'),
    kind: 'boat_ride' as const,
    titleI18n: i18n('Yamuna Boat Ride at Keshi Ghat', 'केशी घाट पर यमुना नौका विहार'),
    descriptionI18n: i18n(
      'A 45-minute boat ride along the Vrindavan ghats, timed for sunrise or the evening Yamuna aarti.',
    ),
    pricePaise: 300_00,
    durationMin: 45,
    maxGroupSize: 8,
    cancellationPolicy: { freeUntilHoursBefore: 6 },
    isPublished: true,
  };
  await prisma.experience.upsert({
    where: { id: experienceId },
    create: { id: experienceId, ...experience },
    update: experience,
  });
  // 06:30 and 17:30 IST = 01:00 and 12:00 UTC.
  for (let d = 1; d <= 14; d++) {
    for (const utcHour of [1, 12]) {
      const startsAt = new Date(utcMidnight(d).getTime() + utcHour * 3_600_000);
      await prisma.experienceSlot.upsert({
        where: { experienceId_startsAt: { experienceId, startsAt } },
        create: { experienceId, startsAt, capacity: 8 },
        update: {},
      });
    }
  }
}

/** Pandit Ji: two demo pandits offering puja, path and jyotish/palmistry consultations. */
async function seedPandits(adminId: string, password: string): Promise<void> {
  const pandits = [
    {
      key: 'pandit-radheshyam',
      email: 'pandit.radheshyam@tirthnow.local',
      phone: '+919876500088',
      owner: 'Pt. Radheshyam Shastri',
      name: 'Pt. Radheshyam Shastri (Vrindavan)',
      city: 'vrindavan',
      profile: {
        experienceYears: 22,
        languages: ['hi', 'braj', 'sa'],
        specialities: ['puja', 'path', 'palmistry'],
        sampradaya: 'Gaudiya Vaishnav',
        about:
          'Trained at a Vrindavan gurukul; performs katha, sanskar and Sundarkand across Braj with a team of two assistant pandits.',
        homeVisits: true,
        videoConsults: true,
      },
    },
    {
      key: 'pandit-keshav',
      email: 'pandit.keshav@tirthnow.local',
      phone: '+919876500099',
      owner: 'Acharya Keshav Dev Mishra',
      name: 'Acharya Keshav Dev Mishra (Mathura)',
      city: 'mathura',
      profile: {
        experienceYears: 30,
        languages: ['hi', 'en', 'sa'],
        specialities: ['puja', 'path', 'jyotish', 'astrology'],
        sampradaya: 'Vedic (Shukla Yajurveda)',
        about:
          'Jyotish acharya and karmakandi pandit from Mathura; known for griha pravesh, Rudrabhishek and kundli milan.',
        homeVisits: true,
        videoConsults: true,
      },
    },
  ];
  const ids: Record<string, { vendorId: string; cityId: string }> = {};
  for (const p of pandits) {
    const owner = await upsertPortalUser({
      key: p.key,
      email: p.email,
      password,
      displayName: p.owner,
      phone: p.phone,
      roles: [{ key: 'user' }],
    });
    const vendorId = await upsertVendor(p.key, {
      ownerUserId: owner,
      type: 'pandit',
      profile: p.profile,
      legalName: p.owner,
      displayName: p.name,
      cityId: sid(`city:${p.city}`),
      status: 'active',
      approvedAt: new Date(),
      approvedById: adminId,
    });
    await grantRoles(owner, [{ key: 'vendor_owner', vendorId }]);
    ids[p.key] = { vendorId, cityId: sid(`city:${p.city}`) };
  }
  type Kind = 'puja' | 'path' | 'jyotish' | 'palmistry' | 'astrology' | 'sankalp' | 'abhishek';
  const services: {
    key: string;
    pandit: string;
    kind: Kind;
    en: string;
    hi: string;
    desc: [string, string];
    price: number;
    min: number;
    times: number[]; // IST hours
    capacity?: number; // families per slot (default 1)
  }[] = [
    {
      key: 'giriraj-sankalp',
      pandit: 'pandit-radheshyam',
      kind: 'sankalp',
      en: 'Giriraj Ji Sankalp Seva',
      hi: 'गिरिराज जी संकल्प सेवा',
      desc: [
        'Panditji takes your sankalp at Giriraj Ji in Govardhan and does the jaap for your wish. Mantra and jaap count follow your sankalp; a photo and video of the sankalp are shared after the seva.',
        'पंडित जी गोवर्धन में गिरिराज जी के सामने आपका संकल्प लेकर आपकी मनोकामना के लिए जाप करेंगे। मंत्र और जाप संख्या आपके संकल्प के अनुसार; सेवा के बाद फोटो और वीडियो भेजे जाएँगे।',
      ],
      price: 1100_00,
      min: 60,
      times: [7, 18],
      capacity: 25,
    },
    {
      key: 'giriraj-abhishek',
      pandit: 'pandit-radheshyam',
      kind: 'abhishek',
      en: 'Giriraj Ji Abhishek Seva',
      hi: 'गिरिराज जी अभिषेक सेवा',
      desc: [
        'Abhishek of Shri Giriraj Ji Maharaj at Danghati Mandir, Govardhan: Ganga jal and rabdi abhishek, itar samarpan, live video darshan, a recording of the seva and prasad with blessings.',
        'दानघाटी मंदिर, गोवर्धन में श्री गिरिराज जी महाराज का अभिषेक: गंगा जल और रबड़ी से अभिषेक, इत्र समर्पण, लाइव वीडियो दर्शन, सेवा की रिकॉर्डिंग और प्रसाद व आशीर्वाद।',
      ],
      price: 13_008_13, // = ₹16,000 for the pilgrim with GST and platform fee
      min: 90,
      times: [6, 16],
      capacity: 2,
    },
    {
      key: 'mathura-sankalp',
      pandit: 'pandit-keshav',
      kind: 'sankalp',
      en: 'Vishram Ghat Sankalp & Jaap',
      hi: 'विश्राम घाट संकल्प एवं जाप',
      desc: [
        'Sankalp on the Yamuna at Vishram Ghat, Mathura, with mantra jaap by Acharya ji for your wish.',
        'मथुरा के विश्राम घाट पर यमुना तट पर संकल्प, आपकी मनोकामना के लिए आचार्य जी द्वारा मंत्र जाप।',
      ],
      price: 2100_00,
      min: 90,
      times: [6, 17],
      capacity: 15,
    },
    {
      key: 'satyanarayan',
      pandit: 'pandit-radheshyam',
      kind: 'puja',
      en: 'Satyanarayan Katha & Puja',
      hi: 'सत्यनारायण कथा एवं पूजा',
      desc: [
        'Full katha with havan and prasad vidhi. Samagri list shared after booking.',
        'हवन और प्रसाद विधि सहित पूर्ण कथा। बुकिंग के बाद सामग्री सूची भेजी जाएगी।',
      ],
      price: 2100_00,
      min: 150,
      times: [8, 16],
    },
    {
      key: 'griha-pravesh',
      pandit: 'pandit-keshav',
      kind: 'puja',
      en: 'Griha Pravesh Puja',
      hi: 'गृह प्रवेश पूजा',
      desc: [
        'Vastu shanti, Ganesh puja and havan for a new home.',
        'नए घर के लिए वास्तु शांति, गणेश पूजा और हवन।',
      ],
      price: 5100_00,
      min: 180,
      times: [7, 10],
    },
    {
      key: 'rudrabhishek',
      pandit: 'pandit-keshav',
      kind: 'puja',
      en: 'Rudrabhishek',
      hi: 'रुद्राभिषेक',
      desc: [
        'Abhishek of Shivling with Rudri path — at home or at Bhuteshwar Mahadev.',
        'रुद्री पाठ सहित शिवलिंग अभिषेक — घर पर या भूतेश्वर महादेव में।',
      ],
      price: 3100_00,
      min: 120,
      times: [6, 17],
    },
    {
      key: 'navgrah-shanti',
      pandit: 'pandit-radheshyam',
      kind: 'puja',
      en: 'Navgrah Shanti Puja',
      hi: 'नवग्रह शांति पूजा',
      desc: [
        'Puja and havan for the nine planets, with sankalp in your family name.',
        'आपके परिवार के नाम से संकल्प सहित नवग्रह पूजा और हवन।',
      ],
      price: 3500_00,
      min: 150,
      times: [8],
    },
    {
      key: 'sundarkand',
      pandit: 'pandit-radheshyam',
      kind: 'path',
      en: 'Sundarkand Path',
      hi: 'सुंदरकांड पाठ',
      desc: [
        'Sung path of Sundarkand with harmonium and dholak, followed by Hanuman aarti.',
        'हारमोनियम और ढोलक के साथ सुंदरकांड पाठ, फिर हनुमान आरती।',
      ],
      price: 2500_00,
      min: 180,
      times: [9, 17],
    },
    {
      key: 'bhagwat-path',
      pandit: 'pandit-keshav',
      kind: 'path',
      en: 'Shrimad Bhagwat Path (1 day)',
      hi: 'श्रीमद् भागवत पाठ (1 दिन)',
      desc: [
        'One-day moolpath of the Bhagwat by two Vrindavan acharyas.',
        'वृंदावन के दो आचार्यों द्वारा एक दिवसीय भागवत मूलपाठ।',
      ],
      price: 7100_00,
      min: 360,
      times: [7],
    },
    {
      key: 'gita-path',
      pandit: 'pandit-radheshyam',
      kind: 'path',
      en: 'Gita Path (all 18 chapters)',
      hi: 'गीता पाठ (सभी 18 अध्याय)',
      desc: [
        'Complete Bhagavad Gita recitation with meaning explained in Hindi.',
        'हिंदी अर्थ सहित संपूर्ण भगवद् गीता पाठ।',
      ],
      price: 1500_00,
      min: 120,
      times: [8, 15],
    },
    {
      key: 'kundli',
      pandit: 'pandit-keshav',
      kind: 'jyotish',
      en: 'Kundli Reading (Vedic Jyotish)',
      hi: 'कुंडली विचार (वैदिक ज्योतिष)',
      desc: [
        'Birth chart reading: career, marriage, health and remedies. Share birth date, time and place.',
        'जन्म कुंडली विचार: करियर, विवाह, स्वास्थ्य और उपाय। जन्म तिथि, समय और स्थान बताएँ।',
      ],
      price: 1100_00,
      min: 45,
      times: [11, 14, 18],
    },
    {
      key: 'kundli-milan',
      pandit: 'pandit-keshav',
      kind: 'jyotish',
      en: 'Kundli Milan (Marriage Matching)',
      hi: 'कुंडली मिलान (विवाह)',
      desc: [
        'Guna milan, manglik check and muhurat suggestions for both families.',
        'गुण मिलान, मांगलिक विचार और विवाह मुहूर्त।',
      ],
      price: 1500_00,
      min: 60,
      times: [11, 16],
    },
    {
      key: 'palm-reading',
      pandit: 'pandit-radheshyam',
      kind: 'palmistry',
      en: 'Palmistry (Hast Rekha) Reading',
      hi: 'हस्तरेखा विचार',
      desc: [
        'Reading of the life, heart and fate lines with practical guidance. In person or by video.',
        'जीवन, हृदय और भाग्य रेखा का विचार और मार्गदर्शन। प्रत्यक्ष या वीडियो कॉल पर।',
      ],
      price: 700_00,
      min: 30,
      times: [10, 12, 17],
    },
    {
      key: 'horoscope',
      pandit: 'pandit-keshav',
      kind: 'astrology',
      en: 'Astrology Consultation & Numerology',
      hi: 'ज्योतिष परामर्श और अंक ज्योतिष',
      desc: [
        'Rashi, gochar and numerology guidance with gemstone and mantra remedies.',
        'राशि, गोचर और अंक ज्योतिष परामर्श, रत्न और मंत्र उपाय सहित।',
      ],
      price: 900_00,
      min: 30,
      times: [12, 15, 19],
    },
  ];
  for (const sv of services) {
    const id = sid(`experience:${sv.key}`);
    const owner = ids[sv.pandit];
    if (!owner) continue;
    const data = {
      vendorId: owner.vendorId,
      cityId: owner.cityId,
      kind: sv.kind,
      titleI18n: i18n(sv.en, sv.hi),
      descriptionI18n: i18n(sv.desc[0], sv.desc[1]),
      pricePaise: sv.price,
      durationMin: sv.min,
      maxGroupSize: 50,
      cancellationPolicy: { freeUntilHoursBefore: 24 },
      isPublished: true,
    };
    await prisma.experience.upsert({ where: { id }, create: { id, ...data }, update: data });
    // One booking per slot: a pandit serves one family at a time. IST = UTC + 5:30.
    for (let d = 1; d <= 14; d++) {
      for (const h of sv.times) {
        const startsAt = new Date(utcMidnight(d).getTime() + (h * 60 - 330) * 60_000);
        await prisma.experienceSlot.upsert({
          where: { experienceId_startsAt: { experienceId: id, startsAt } },
          create: { experienceId: id, startsAt, capacity: sv.capacity ?? 1 },
          update: {},
        });
      }
    }
  }
}

/** Sankalp Seva mantras the demo pandits chant per category. */
async function seedSankalpMantras(): Promise<void> {
  const rows: [string, string, string, string, number, string][] = [
    [
      'pandit-radheshyam',
      'health',
      'महामृत्युंजय मंत्र',
      'ॐ त्र्यम्बकं यजामहे सुगन्धिं पुष्टिवर्धनम्। उर्वारुकमिव बन्धनान्मृत्योर्मुक्षीय माऽमृतात्॥',
      1100,
      'पं. राधेश्याम शास्त्री',
    ],
    [
      'pandit-radheshyam',
      'marriage',
      'कात्यायनी मंत्र',
      'ॐ कात्यायनि महामाये महायोगिन्यधीश्वरि। नन्दगोपसुतं देवि पतिं मे कुरु ते नमः॥',
      1008,
      'पं. राधेश्याम शास्त्री',
    ],
    [
      'pandit-radheshyam',
      'santan',
      'संतान गोपाल मंत्र',
      'ॐ देवकीसुत गोविन्द वासुदेव जगत्पते। देहि मे तनयं कृष्ण त्वामहं शरणं गतः॥',
      1008,
      'पं. राधेश्याम शास्त्री',
    ],
    [
      'pandit-radheshyam',
      'manokamna',
      'गिरिराज मंत्र',
      'ॐ श्री गिरिराज धरणाय नमः',
      1100,
      'पं. राधेश्याम शास्त्री',
    ],
    [
      'pandit-radheshyam',
      'family',
      'कृष्ण मंत्र',
      'ॐ कृष्णाय वासुदेवाय हरये परमात्मने। प्रणतः क्लेशनाशाय गोविन्दाय नमो नमः॥',
      108,
      'पं. राधेश्याम शास्त्री',
    ],
    [
      'pandit-keshav',
      'education',
      'सरस्वती मंत्र',
      'ॐ ऐं सरस्वत्यै नमः',
      1008,
      'आचार्य केशव देव मिश्र',
    ],
    ['pandit-keshav', 'career', 'हनुमान मंत्र', 'ॐ हं हनुमते नमः', 1008, 'आचार्य केशव देव मिश्र'],
    [
      'pandit-keshav',
      'wealth',
      'श्री लक्ष्मी मंत्र',
      'ॐ श्रीं ह्रीं श्रीं कमले कमलालये प्रसीद प्रसीद श्रीं ह्रीं श्रीं ॐ महालक्ष्म्यै नमः',
      1008,
      'आचार्य केशव देव मिश्र',
    ],
    [
      'pandit-keshav',
      'griha_pravesh',
      'वास्तु शांति मंत्र',
      'ॐ वास्तोष्पते प्रति जानीह्यस्मान्',
      108,
      'आचार्य केशव देव मिश्र',
    ],
    [
      'pandit-keshav',
      'rin_mukti',
      'ऋणमोचन मंगल स्तोत्र',
      'ॐ अं अंगारकाय नमः',
      1008,
      'आचार्य केशव देव मिश्र',
    ],
    [
      'pandit-keshav',
      'pitru_shanti',
      'पितृ गायत्री',
      'ॐ पितृगणाय विद्महे जगत् धारिणी धीमहि तन्नो पितृो प्रचोदयात्',
      1008,
      'आचार्य केशव देव मिश्र',
    ],
  ];
  for (const [pandit, category, name, mantraText, japCount, panditName] of rows) {
    const id = sid(`sankalp-mantra:${pandit}:${category}`);
    const data = {
      vendorId: sid(`vendor:${pandit}`),
      category,
      name,
      mantraText,
      japCount,
      panditName,
    };
    await prisma.sankalpMantra.upsert({ where: { id }, create: { id, ...data }, update: data });
  }
}

async function seedPlatform(): Promise<void> {
  const rules: {
    key: string;
    name: string;
    orderType: 'hotel' | 'cab' | 'food' | 'experience' | null;
    bps: number;
    priority: number;
  }[] = [
    { key: 'global', name: 'Default commission', orderType: null, bps: 1000, priority: 0 },
    { key: 'food', name: 'Food orders', orderType: 'food', bps: 1500, priority: 10 },
    { key: 'cab', name: 'Cab rides', orderType: 'cab', bps: 800, priority: 10 },
  ];
  for (const r of rules) {
    const id = sid(`commission:${r.key}`);
    const data = { name: r.name, orderType: r.orderType, percentBps: r.bps, priority: r.priority };
    await prisma.commissionRule.upsert({ where: { id }, create: { id, ...data }, update: data });
  }

  const templates = [
    {
      key: 'aarti_reminder',
      channel: 'push' as const,
      title: i18n('Aarti in {{minutes}} minutes', '{{minutes}} मिनट में आरती'),
      body: i18n(
        '{{aartiName}} at {{templeName}} starts at {{time}}.',
        '{{templeName}} में {{aartiName}} {{time}} बजे।',
      ),
      variables: ['minutes', 'aartiName', 'templeName', 'time'],
    },
    {
      key: 'sos_alert',
      channel: 'sms' as const,
      title: null,
      body: i18n('SOS from {{name}} via Tirth Now. Live location: {{link}}'),
      variables: ['name', 'link'],
    },
    {
      key: 'order_confirmed',
      channel: 'push' as const,
      title: i18n('Booking confirmed', 'बुकिंग पक्की'),
      body: i18n('Your booking {{code}} is confirmed.', 'आपकी बुकिंग {{code}} पक्की हो गई है।'),
      variables: ['code'],
    },
  ];
  for (const t of templates) {
    const data = { titleI18n: t.title ?? undefined, bodyI18n: t.body, variables: t.variables };
    await prisma.notificationTemplate.upsert({
      where: { key_channel: { key: t.key, channel: t.channel } },
      create: { key: t.key, channel: t.channel, ...data },
      update: data,
    });
  }

  const configs: { key: string; kind: 'feature_flag' | 'setting'; value: Prisma.InputJsonValue }[] =
    [
      { key: 'feature.reels', kind: 'feature_flag', value: true },
      { key: 'feature.ai_guide', kind: 'feature_flag', value: true },
      { key: 'feature.transit', kind: 'feature_flag', value: false },
      { key: 'app.min_version', kind: 'setting', value: { android: '1.0.0', ios: '1.0.0' } },
      {
        key: 'safety.helplines',
        kind: 'setting',
        value: [
          { name: 'Emergency (all services)', phone: '112' },
          { name: 'Ambulance', phone: '108' },
          { name: 'Women helpline', phone: '1091' },
          { name: 'Tourist helpline', phone: '1363' },
        ],
      },
    ];
  for (const c of configs) {
    await prisma.appConfig.upsert({
      where: { key: c.key },
      create: c,
      update: { value: c.value, kind: c.kind },
    });
  }
}

async function seedDemoUser(): Promise<void> {
  const id = sid('user:demo');
  const data = {
    firebaseUid: 'demo-user',
    phoneE164: '+919999900001',
    isGuest: false,
    status: 'active' as const,
  };
  await prisma.user.upsert({ where: { id }, create: { id, ...data }, update: data });
  await prisma.userProfile.upsert({
    where: { userId: id },
    create: {
      userId: id,
      displayName: 'Demo Yatri',
      preferredLang: 'hi',
      homeCityId: sid('city:vrindavan'),
    },
    update: { displayName: 'Demo Yatri' },
  });
  await grantRoles(id, [{ key: 'user' }]);
  const contactId = sid('emergency-contact:demo:1');
  const contact = {
    userId: id,
    name: 'Sita Devi',
    phoneE164: '+919999900002',
    relation: 'mother',
    priority: 1,
  };
  await prisma.emergencyContact.upsert({
    where: { id: contactId },
    create: { id: contactId, ...contact },
    update: contact,
  });
}

/** Demo creator "adiyogi" with four 20-second Hindi reels (assets/demo-reels). */
const DEMO_REELS = [
  {
    key: 'banke-bihari',
    temple: 'banke-bihari',
    caption: 'बाँके बिहारी जी की गलियों से एक झलक 🙏 #radheradhe #vrindavan #bankebihari #darshan',
    hashtags: ['radheradhe', 'vrindavan', 'bankebihari', 'darshan'],
    likes: 1240,
    views: 18400,
  },
  {
    key: 'prem-mandir',
    temple: 'prem-mandir',
    caption: 'प्रेम मंदिर की शाम ✨ रोशनी, संगमरमर और भक्ति #premmandir #vrindavan #braj',
    hashtags: ['premmandir', 'vrindavan', 'braj'],
    likes: 2310,
    views: 30200,
  },
  {
    key: 'yamuna-aarti',
    temple: null,
    caption: 'यमुना किनारे की शाम 🪔 आरती, नाव और दीपदान #yamuna #aarti #vrindavan #ghat',
    hashtags: ['yamuna', 'aarti', 'vrindavan', 'ghat'],
    likes: 980,
    views: 12650,
  },
  {
    key: 'braj-yatra',
    temple: 'iskcon-krishna-balaram-mandir',
    caption:
      'ब्रज की यात्रा — परिक्रमा, कीर्तन और होली के रंग 🌸 #braj #govardhan #iskcon #holi #parikrama',
    hashtags: ['braj', 'govardhan', 'iskcon', 'holi', 'parikrama'],
    likes: 1675,
    views: 21900,
  },
] as const;

async function seedDemoCreator(): Promise<void> {
  const userId = sid('user:adiyogi');
  const user = {
    firebaseUid: 'demo-adiyogi',
    phoneE164: '+919999900010',
    isGuest: false,
    status: 'active' as const,
  };
  await prisma.user.upsert({
    where: { id: userId },
    create: { id: userId, ...user },
    update: user,
  });
  await prisma.userProfile.upsert({
    where: { userId },
    create: {
      userId,
      displayName: 'adiyogi',
      preferredLang: 'hi',
      homeCityId: sid('city:vrindavan'),
    },
    update: { displayName: 'adiyogi' },
  });
  await grantRoles(userId, [{ key: 'user' }]);
  const now = Date.now();
  for (const [i, r] of DEMO_REELS.entries()) {
    const videoId = sid(`media:demo-reel:${r.key}`);
    const media = {
      ownerUserId: userId,
      kind: 'video' as const,
      storageKey: `demo-reels/${r.key}.mp4`,
      mimeType: 'video/mp4',
      width: 1080,
      height: 1920,
      durationMs: 20_000,
      status: 'ready' as const,
    };
    await prisma.mediaAsset.upsert({
      where: { id: videoId },
      create: { id: videoId, ...media },
      update: media,
    });
    const id = sid(`reel:adiyogi:${r.key}`);
    const reel = {
      userId,
      videoMediaId: videoId,
      caption: r.caption,
      hashtags: [...r.hashtags],
      cityId: sid('city:vrindavan'),
      templeId: r.temple ? sid(`temple:${r.temple}`) : null,
      durationMs: 20_000,
      playbackUrl: `/demo-media/${r.key}.mp4`,
      posterUrl: `/demo-media/${r.key}.jpg`,
      status: 'published' as const,
      deletedAt: null,
      moderationStatus: 'approved' as const,
      likeCount: r.likes,
      viewCount: r.views,
      score: 100 - i,
      createdAt: new Date(now - (i + 1) * 3_600_000),
    };
    await prisma.reel.upsert({ where: { id }, create: { id, ...reel }, update: reel });
  }
  // The demo yatri follows adiyogi, so the Following tab has reels.
  await prisma.follow.upsert({
    where: { followerId_followeeId: { followerId: sid('user:demo'), followeeId: userId } },
    create: { followerId: sid('user:demo'), followeeId: userId },
    update: {},
  });
}

/**
 * SEED_DEMO_CONTENT=false (release): skip content that is demo-only or not yet licensed for
 * commercial use — the Brijya catalogue, the demo creator and its reels (non-commercial
 * voice-over) and the demo pilgrim account — and unpublish anything an earlier seed created.
 */
const DEMO_CONTENT = process.env.SEED_DEMO_CONTENT !== 'false';

async function hideBrijya(): Promise<void> {
  await prisma.product.updateMany({
    where: { vendorId: sid('vendor:brijya') },
    data: { isPublished: false },
  });
}

async function hideDemoReels(): Promise<void> {
  await prisma.reel.updateMany({
    where: { userId: sid('user:adiyogi') },
    data: { deletedAt: new Date() },
  });
}

async function main(): Promise<void> {
  if (process.env.NODE_ENV === 'production' && process.env.SEED_ALLOW_PRODUCTION !== 'true') {
    throw new Error(
      'Refusing to seed a production database (set SEED_ALLOW_PRODUCTION=true to override).',
    );
  }
  const adminPassword = process.env.SEED_ADMIN_PASSWORD ?? 'TirthNow@Admin123';
  const vendorPassword = process.env.SEED_VENDOR_PASSWORD ?? 'TirthNow@Vendor123';

  await seedCatalog();
  const adminId = await upsertPortalUser({
    key: 'admin',
    email: 'admin@tirthnow.local',
    password: adminPassword,
    displayName: 'Tirth Now Admin',
    roles: [{ key: 'user' }, { key: 'admin' }, { key: 'super_admin' }],
  });
  await seedHotelVendor(adminId, vendorPassword);
  await seedTransportAndFoodVendor(adminId, vendorPassword);
  await seedDharamshalaAndStore(adminId, vendorPassword);
  await seedPandits(adminId, vendorPassword);
  await seedSankalpMantras();
  await seedPlatform();
  if (DEMO_CONTENT) {
    await seedDemoUser();
    await seedDemoCreator();
  } else {
    await hideDemoReels();
  }

  const counts = {
    cities: await prisma.city.count(),
    temples: await prisma.temple.count(),
    aarti: await prisma.aartiSchedule.count(),
    hotels: await prisma.hotel.count(),
    roomNights: await prisma.roomInventory.count(),
    vehicles: await prisma.vehicle.count(),
    menuItems: await prisma.menuItem.count(),
    users: await prisma.user.count(),
    reels: await prisma.reel.count(),
  };
  console.log('Seed complete', counts);
  console.log(`
Portal logins (local only):
  admin   admin@tirthnow.local        ${process.env.SEED_ADMIN_PASSWORD ? '(SEED_ADMIN_PASSWORD)' : adminPassword}
  vendor  hotel.owner@tirthnow.local  ${process.env.SEED_VENDOR_PASSWORD ? '(SEED_VENDOR_PASSWORD)' : vendorPassword}
  vendor  cabs.owner@tirthnow.local   ${process.env.SEED_VENDOR_PASSWORD ? '(SEED_VENDOR_PASSWORD)' : vendorPassword}
Mobile demo user (mock Firebase token):
  mock:demo-user:+919999900001`);
}

main()
  .catch((err: unknown) => {
    console.error(err);
    process.exitCode = 1;
  })
  .finally(() => {
    void prisma.$disconnect();
  });

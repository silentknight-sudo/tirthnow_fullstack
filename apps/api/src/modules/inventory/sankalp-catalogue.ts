/**
 * Sankalp Seva categories (the pilgrim's wish). Apps read names from
 * `GET /v1/sankalp/categories`; mantras are stored per category by each vendor.
 */
export interface SankalpCategory {
  key: string;
  en: string;
  hi: string;
}

export const SANKALP_CATEGORIES: readonly SankalpCategory[] = [
  { key: 'health', en: 'Health & wellness', hi: 'स्वास्थ्य एवं आरोग्य' },
  { key: 'marriage', en: 'Marriage & married life', hi: 'विवाह एवं वैवाहिक जीवन' },
  { key: 'santan', en: 'Blessing of a child', hi: 'संतान प्राप्ति' },
  { key: 'education', en: 'Success in studies', hi: 'शिक्षा में सफलता' },
  { key: 'career', en: 'Job & career', hi: 'नौकरी एवं करियर' },
  { key: 'wealth', en: 'Wealth & prosperity', hi: 'धन एवं समृद्धि' },
  { key: 'family', en: 'Family wellbeing', hi: 'परिवार कल्याण' },
  { key: 'griha_pravesh', en: 'New home', hi: 'गृह प्रवेश' },
  { key: 'rin_mukti', en: 'Freedom from debt', hi: 'ऋण मुक्ति' },
  { key: 'pitru_shanti', en: 'Peace for ancestors', hi: 'पितृ शांति' },
  { key: 'manokamna', en: 'Wish fulfilment', hi: 'मनोकामना पूर्ति' },
  { key: 'other', en: 'Other sankalp', hi: 'अन्य संकल्प' },
];

export const SANKALP_KEYS = SANKALP_CATEGORIES.map((c) => c.key);

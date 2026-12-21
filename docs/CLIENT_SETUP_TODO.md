# Client setup TODO — accounts and keys needed for production

Everything runs locally on mocks. These are required before staging/production.
Lead times matter: start the slow ones (★) early.

| # | Item | Needed for | Env / artefact | Notes |
|---|---|---|---|---|
| 1 | Firebase project (Auth: phone, Google, Apple, anonymous; FCM; Crashlytics) | Mobile login, push | `FIREBASE_*`, `google-services.json`, `GoogleService-Info.plist` | Enable App Check for phone auth abuse protection. |
| 2 | Apple Developer account + Sign in with Apple key | iOS release, Apple login | Codemagic signing | ★ Org enrolment needs D-U-N-S number. |
| 3 | Google Play Console | Android release | Upload keystore | |
| 4 | ★ Razorpay account + KYC, **Route** enabled, webhook secret | Payments, vendor payouts | `RAZORPAY_*` | Route activation needs a separate request to Razorpay. |
| 5 | ★ MSG91 account + **TRAI DLT** entity & template registration | SMS (SOS, OTP fallback, booking) | `MSG91_*`, template ids in `notification_templates` | DLT approval can take 1–3 weeks. |
| 6 | ★ WhatsApp Business (Meta) verification + message templates | SOS + booking messages | `WHATSAPP_*` | Stays mocked until approved. |
| 7 | Google Cloud project: Maps (Routes API, Maps SDK Android/iOS), Speech-to-Text, Text-to-Speech, Vision | Maps, voice, landmark recognition | `GOOGLE_MAPS_API_KEY`, `GOOGLE_CLOUD_API_KEY` | Cabs: enable Routes API, Places API (New), Geocoding API on the server key and set `MAPS_PROVIDER=google` on Render; enable Maps SDK for Android on an app key restricted to the package + SHA-1 and save it as GitHub secret `MAPS_API_KEY`. Separate restricted keys: server Maps key, server key limited to Speech/TTS/Vision, and app keys per platform. |
| 8 | Anthropic (Claude) API key | AI guide, planner, moderation | `ANTHROPIC_API_KEY`, `LLM_MODEL_*` | Defaults `claude-opus-5-5` / `claude-haiku-5-5` (ADR-0015). |
| 8b | Google Gemini API key (alternative to Claude) | AI guide, planner, moderation, voice translate | `LLM_PROVIDER=gemini`, `GEMINI_API_KEY`, `GEMINI_MODEL_*` | Create at aistudio.google.com/apikey; set on Render (Environment), never in code. |
| 9 | OpenAI API key (embeddings only) | RAG knowledge base | `OPENAI_API_KEY` | `text-embedding-3-small`, 1536 dimensions. |
| 10 | Cloudflare account: R2 buckets (public + private), Stream (or Mux) | Media, reels | `S3_*`, `CF_STREAM_*` / `MUX_*` | |
| 11 | OpenWeather API key | Weather | `OPENWEATHER_API_KEY` | |
| 12 | Transit partner (train search API) | Transit | TBD | Mock + IRCTC deep links until chosen. |
| 13 | Sentry org + projects (api, vendor-portal, admin-portal, mobile) | Error tracking | `SENTRY_DSN`, `NEXT_PUBLIC_SENTRY_DSN` | |
| 14 | Codemagic account linked to repo | Store builds | `codemagic.yaml` | |
| 15 | Production hosting target (API, worker, Postgres 16 with pgvector, Redis) | Deploy | Deploy workflow secrets | Choose in Phase 6. |
| 16 | Transactional email provider (SES / Postmark) + domain DNS (SPF, DKIM) | Portal emails | `SMTP_*` | |
| 17 | Legal: privacy policy, terms, refund/cancellation policy, Data Protection (DPDP Act 2023) notices | Store listings, payments | URLs in `app_config` | |
| 18 | **Verify seeded content**: temple list, coordinates and every aarti time (`apps/api/prisma/seed/catalog-data.ts`) with each temple or a local content team | Catalog, AI guide (quotes aarti times from the DB) | — | Seed times are realistic samples, not verified timings. |
| 19 | **Decide Node.js runtime**: spec says Node 20, which reached end-of-life in April 2026. Recommend Node 22 LTS for CI and production images | Security patches | `.nvmrc`, Dockerfiles | See ADR-0007. |
| 20 | **Final app identity**: package / bundle id (now `com.tirthnow.tirth_now`), launcher icons, splash, store listing text and screenshots (en + hi) | Store release | `android/app/build.gradle.kts`, Xcode project | Changing the id after launch is not possible. |
| 21 | Razorpay **key id** for the app build and Firebase files placed in the app | Mobile release builds | `--dart-define=AUTH_PROVIDER=firebase PAYMENT_PROVIDER=razorpay RAZORPAY_KEY_ID=…`; `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist` | Key id is public; never put the Razorpay secret in the app. |
| 22 | Production API origin(s) for the app and CORS for any web build | Mobile release | `--dart-define=API_BASE_URL`, `CORS_ORIGINS` | |
| 23 | **Partner portal domain** (e.g. partners.tirthnow.in) and static hosting (Vercel/Cloudflare Pages) | Vendor portal | `NEXT_PUBLIC_API_BASE_URL` at build; add the origin to `CORS_ORIGINS`; set `VENDOR_PORTAL_URL` for email links | Needs the email provider (row 16) for password-reset and OTP emails. |

## Message templates to register (rows 5 and 6)

Until these are approved the API uses the mock SMS / WhatsApp adapters. After approval,
add a row per key and channel in `notification_templates` (admin portal → templates)
with the gateway id; text in the row overrides the built-in wording.

| Key | Channel | Variables (in order) | Purpose |
|---|---|---|---|
| `sos_alert` | SMS (DLT) | `name`, `link`, `police` | Alert emergency contacts with the live-location link |
| `sos_alert` | WhatsApp (utility) | `name`, `link`, `police` | Same, on WhatsApp |
| `sos_resolved` | SMS (DLT) | `name` | Tell contacts the traveller is safe |

Push notifications need no registration beyond the Firebase project (row 1); the
mobile app must create the Android channels `orders`, `aarti`, `sos` and `general`.

## Trip messages and family links (Dec 2026)

- **WhatsApp (Meta Cloud API)**: get these four templates approved (Utility category, en + hi),
  then set the names in Admin → Messages → Templates: `trip_confirmation` (name, code, service,
  date, pickup, drop, amount, support), `trip_pickup` (name, pickup, code, support), `trip_drop`
  (name, drop, code, support), `trip_share_link` (name, link). Set `WHATSAPP_PROVIDER=meta`.
- **Email**: an SMTP account (`EMAIL_PROVIDER=smtp`) with SPF/DKIM on the sending domain.
- **SMS fallback**: MSG91 + DLT registration of the same four texts (`SMS_PROVIDER=msg91`).
- `SUPPORT_CONTACT`: the support phone or email printed in every message.
- Until then the mock adapters record every message; Admin → Messages shows them.
- Live location while the app is fully closed (background location) needs the Play Store
  background-location declaration and is not enabled yet.

## Content the client team prepares (Phase 2)

- **Knowledge base**: approve the catalog sync (`POST /v1/admin/knowledge-documents/sync-catalog`)
  and upload vetted guides (parikrama, etiquette, festival stories) as text or PDF. Only
  approved documents are quoted by the AI guide.
- **Commission rules**: at least one global rule (`/v1/admin/commission-rules`) before
  the first booking; vendor-specific rules for launch partners.
- **Helplines**: `safety.helplines` setting in `/v1/admin/config` (defaults to 112).

## Demo reels (`apps/api/assets/demo-reels`)

The four seeded "adiyogi" reels use Canva-generated images, an original score
generated in code (no third-party music), and a Hindi voice-over made with the
open-source Piper voice `hi_IN-priyamvada-medium`. That voice's training data is
licensed **CC BY-NC-SA 4.0 (non-commercial)**. Before a commercial launch,
re-record the voice-overs with a voice artist or a licensed commercial TTS
(e.g. Google Cloud or Azure Hindi voices), or remove these demo reels.

## Aarti content and demo data (client brief, Nov 2026)

- **Aarti lyrics** (`apps/mobile/assets/aarti/aartis.json`): traditional texts of *Aarti Kunj Bihari Ki*, *Om Jai Jagdish Hare* and the *Hare Krishna Mahamantra*. Please have each temple confirm the version they sing and which aartis to add.
- **Aarti audio**: currently a recitation with the same free, non-commercial Hindi voice as the demo reels plus a generated drone. Replace with licensed recordings (ideally from the temples) before launch.
- **Demo pilgrims** (Live Crowd card, People screen): AI-generated sample faces, always labelled DEMO. Remove or replace with real, consented users before launch.
- **Live crowd counts** shown on Home are sample numbers derived from the temple crowd level until a real footfall source is connected.

## Online vendor KYC (partner app, Nov 2026)

Today the partner app uploads document photos and an admin checks them (auto-approved while
`VENDOR_AUTO_APPROVE=true`). Fully online verification needs one KYC provider account and a
payout provider; each would be added as a `core/providers/kyc` adapter (mock + real).

| What | Options | Needs |
|---|---|---|
| Aadhaar (consent-based) | DigiLocker via a partner (Surepass, IDfy, Signzy, HyperVerge), or Aadhaar offline XML / OTP e-KYC through a licensed KUA | Provider account + API key; DigiLocker partner onboarding |
| PAN, GSTIN, FSSAI, RC, driving licence | Same providers' verification APIs (match name and number with government records) | Same account |
| Bank account | Penny-drop: Razorpay Fund Account Validation or Cashfree Verification | Razorpay/Cashfree account (already listed for payments) |
| Liveness / selfie match | HyperVerge, IDfy face match | Optional, same provider |

Rough cost: ₹2–10 per check. Send the chosen provider's sandbox keys and we wire it in.

## Temple content, store catalogue and cab addresses (Nov 2026)

- **Temple facts** (`apps/api/prisma/seed/temple-facts.ts`): when built, why famous, specialities,
  pilgrims per year and the Prohibited list for all 30 seeded temples. Visitor numbers are public
  estimates — the content team should confirm them (and edit via admin later).
- **Temple Store catalogue**: the 20 categories and sub-categories from the client's master
  catalogue live in `apps/api/src/modules/inventory/store-catalogue.ts`. Vendors pick a category
  and sub-category when listing; check FSSAI, wildlife (morpankh) and labelling rules before
  approving products, as the catalogue's legal notes say.
- **Aarti-start push**: works with the app closed once Firebase Cloud Messaging is set up
  (`PUSH_PROVIDER=fcm`, see the Firebase section). Until then it is mocked.
- **Cab destinations**: today pickup is the phone's GPS and drop is a temple or a popular place
  (stations, bus stands, ghats). Typing any street address needs a maps key — Google Places
  Autocomplete or Ola Maps / MapmyIndia — to be added as a `core/providers/maps` adapter.

## Brijya catalogue (Dec 2026)

- The 618 Brijya products (names, prices, photos) were imported from the catalogue PDF the client sent
  (source: brijya.com). Confirm Brijya has agreed to list on TirthNow and to the use of its photos, and
  have Brijya check prices, stock and sizes from the partner app. Prices are the smallest size; the size
  range is in each description until size variants are added.

## Mathura mandir guide (Dec 2026)

- Ten Mathura temples now use the text and photos from the client's "Mathura ke Pramukh Mandir" guide.
  Confirm we may use those photos (source not stated in the guide).
- Five temples were added from the guide: Rangeshwar Mahadev, Gayatri Tapobhumi, Dirgh Vishnu,
  Adi Varah and Kali Mata (Cantt). Their map coordinates are approximate and they have no aarti
  times yet — send verified coordinates and aarti times (or add them in the admin panel).

## Legal and Play Store (Dec 2026)

Done in code: privacy policy, terms, refund policy, grievance and account-deletion pages (app → Profile →
Legal & policies, and website `/legal/...`), in-app account deletion, SOS / AI / temple / pandit /
marketplace disclaimers, a prominent location disclosure before trip sharing, open-source licences screen,
FSSAI licence check before food listings, morpankh wildlife declaration, and release switches
(`SEED_DEMO_CONTENT=false`, `--dart-define=DEMO_CONTENT=false`) that remove demo and unlicensed content.

Needs the client:
- Fill `docs/legal/operator.json`: legal entity name, registered address, support email (e.g. a tirthnow.com mailbox), Grievance Officer
  name and email, then regenerate and have a lawyer review `docs/legal/legal.json`.
- Policy URLs are live on the website: https://tirthnow.com/legal/privacy/, /terms/, /refund/, /grievance/, /deletion/ — use them in the Play listing, Data Safety form and account-deletion URL field.
- Written licences (or replacements) for the Brijya catalogue, the Mathura guide photos, aarti audio, the
  demo reel voice-overs and the promo video voice and music.
- GST registration and Section 52 TCS set-up with a CA; Razorpay Route KYC; TRAI DLT registration.
- Release keystore, AAB build with `DEMO_CONTENT=false`, `AUTH_PROVIDER=firebase`, `PAYMENT_PROVIDER=razorpay`.

## Coins and referrals (Dec 2026)

- Coin value decided: 1 coin = 1 paisa (`REWARD_COIN_VALUE_PAISE=1`); coins pay at most the platform fee. Still needed:
  final coin amounts (`REWARD_*` env) and T&C for the rewards programme.

## Live crowd (Dec 2026)

- Google Maps has no official API for "popular times" / live busyness. The app reads it through
  **BestTime.app** (uses Google's popular-times data): create an account, buy credits, put the
  private key in `BESTTIME_API_KEY_PRIVATE` and set `CROWD_PROVIDER=besttime` on Render.
- Until then the Live crowd screen shows an estimate from a typical temple day and each temple's
  usual crowd level (labelled "Estimate").
- People counts are approximate: busy % × the temple's peak capacity (`peakCapacity`, from the
  crowd level). Temple managements can give real peak numbers to make them more accurate.

## ElevenLabs (human voice)

- Create an ElevenLabs account, pick a plan (credits are per character) and an API key.
- Choose the voice(s): copy the Voice ID of a Hindi-capable voice. Set on Render:
  `TTS_PROVIDER=elevenlabs`, `ELEVENLABS_API_KEY`, `ELEVENLABS_VOICE_ID` (optional `ELEVENLABS_VOICE_ID_HI`).
  AI Pandit Ji: set `ELEVENLABS_PANDIT_AGENT_ID=agent_7501mabrq9z6eatts0ysaa6k2b7h` (agent "TirthNow AI Pandit Ji", Hindi voice Aman) on the API. The agent must be in the same ElevenLabs workspace as `ELEVENLABS_API_KEY`.
  Live voice call: set `ELEVENLABS_AGENT_ID` (agent "TirthNow Guide" in the ElevenLabs dashboard → Agents) on the API; the same API key is used.
- Used by the AI Guide's spoken answers and the Yatra Journey narration. Audio is cached per text,
  so repeated lines cost nothing. The jaap banner keeps the phone's voice (it repeats every few seconds).

## Firebase hookup (step by step)

1. Firebase console → new project. Authentication → Sign-in method → enable **Phone**.
2. Add two Android apps: `com.tirthnow.tirth_now` (customer) and `app.tirthnow.tirth_now_vendor` (partner).
3. Release key: create one keystore once (`keytool -genkey -v -keystore release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias tirthnow`)
   and keep it safe. Add its SHA-1 and SHA-256 (`keytool -list -v -keystore release.jks`) to both Android apps.
4. Download `google-services.json` (after both apps are added it covers both).
5. GitHub → repo Settings → Secrets → Actions: `GOOGLE_SERVICES_JSON` (file contents),
   `ANDROID_KEYSTORE_BASE64` (`base64 -w0 release.jks`), `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`,
   `ANDROID_KEY_PASSWORD`. The APK workflows then build with Firebase sign-in and the stable key.
6. Firebase → Project settings → Service accounts → Generate new private key. On Render set
   `FIREBASE_AUTH_PROVIDER=firebase`, `PUSH_PROVIDER=fcm`, `FIREBASE_PROJECT_ID`, `FIREBASE_CLIENT_EMAIL`,
   `FIREBASE_PRIVATE_KEY` from that JSON, then deploy. Do steps 5 and 6 together: a Firebase app with a
   mock API (or the reverse) cannot sign in.
7. Phones with the old debug-signed APK must uninstall it once; later updates install over it.

- **Chadhava seva partner**: the seeded "Braj Chadhava Seva" vendor is a demo. Onboard a real seva partner (store vendor, category `chadhava`) who places offerings at the temples and shares proof with pilgrims.

## Live aarti channels (mobile `/live`)

The list is in `apps/mobile/lib/features/live/data/live_darshan.dart`. Confirm with each temple that these are
their official channels: Banke Bihari (`@Thakurji.ShriBankeBihariji`), ISKCON Vrindavan (`@iskconvrndavan`),
Vrindavan Chandrodaya Mandir (channel `UCFi2lv2x3yo8Ha2jciDzD2w`). No official channel was found yet for Prem
Mandir, Shri Krishna Janmabhoomi, Radha Raman, Radha Vallabh or Shriji (Barsana); add them once confirmed.

## AI guide: India temple data (Dec 2026)

- `apps/api/src/modules/ai/data/india-temples.ts` holds about 60 major temples and tirthas outside Braj (place, deity, short history, how to reach, best season). It uses general published facts; the content team should check each entry and add temples the client wants. No aarti or darshan times are stored there.
- Better free-form answers need a real model: set `LLM_PROVIDER=gemini` and `GEMINI_API_KEY` on Render. ElevenLabs keys only give the voice (speech and the live call), not the text answers.

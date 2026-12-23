# Tirth Now — Integrations

Every third-party service is reached through an interface in
`apps/api/src/core/providers/<name>/`. Each has:

- `<name>.provider.ts` — the interface + DI token
- `<vendor>.adapter.ts` — real implementation
- `mock.adapter.ts` — deterministic local implementation (no network)
- `<name>.module.ts` — picks the adapter from env at boot

All real adapters share a `HttpCallPolicy`: timeout (default 10 s), retries with
exponential backoff + jitter on network errors/5xx/429 (default 3), circuit
breaker per provider, and structured logging with the request id. Retries are
**never** applied to non-idempotent calls unless the provider supports an
idempotency key (Razorpay does; we always send one).

`NODE_ENV=production` refuses to boot with any `*_PROVIDER=mock` except those
explicitly allowed by `ALLOW_MOCK_PROVIDERS`, a comma list of capability names
(`firebase_auth`, `email`, `storage`, `maps`, `payment`, `push`, `sms`, `whatsapp`,
`weather`, `video`, `moderation`, `llm`, `embedding`, `stt`, `tts`, `vision`). Selecting a
real adapter without its credentials also fails at boot. The check lives in
`apps/api/src/core/config/env.schema.ts`.

The shared call policy is `callWithPolicy()` in
`apps/api/src/core/providers/call-policy.ts` (timeout, exponential backoff with
full jitter, retry only on network errors / 429 / 5xx) with a per-provider circuit
breaker (5 consecutive transient failures → open for 30 s → `503 PROVIDER_UNAVAILABLE`).
Non-2xx HTTP responses become `ProviderHttpError` (`core/providers/http-error.ts`).

Every provider below is implemented (Phase 2) with a real adapter and a mock, except
Transit (mock only until a data partner is chosen, ADR-0012). Mock outboxes for email,
push, SMS and WhatsApp are visible at `GET /v1/dev/outbox` (non-production).

---

| Interface | Selector env | Real adapter(s) | Env vars (real) | Mock behaviour |
|---|---|---|---|---|
| `FirebaseAuthProvider` | `FIREBASE_AUTH_PROVIDER=mock\|firebase` | firebase-admin `verifyIdToken(token, checkRevoked)` | `FIREBASE_PROJECT_ID`, `FIREBASE_CLIENT_EMAIL`, `FIREBASE_PRIVATE_KEY` | Accepts `mock:<uid>`, `mock:<uid>:<+E164>`, `mock:<uid>:<email>`, `mock:<uid>:<+E164>:<email>`; `mock:guest:<uid>` = anonymous. Anything else → `AUTH_INVALID_FIREBASE_TOKEN`. |
| `PushProvider` | `PUSH_PROVIDER=mock\|fcm` | FCM HTTP v1 via firebase-admin `sendEachForMulticast` (batches of 500, Android channel + APNs priority) | (same Firebase vars) | In-memory outbox; tokens starting with `invalid` are reported dead (and removed from `devices`). |
| `SmsProvider` | `SMS_PROVIDER=mock\|msg91` | MSG91 Flow API v5 (DLT templates; template id from `notification_templates.dlt_template_id`) | `MSG91_AUTH_KEY`, `MSG91_SENDER_ID`, `MSG91_DLT_ENTITY_ID` | Outbox; numbers added to `rejectNumbers` fail permanently (tests). A template without a DLT id is refused by the real adapter. |
| `WhatsAppProvider` | `WHATSAPP_PROVIDER=mock\|meta` | WhatsApp Business Cloud API, template messages (Graph v21.0) | `WHATSAPP_PHONE_NUMBER_ID`, `WHATSAPP_ACCESS_TOKEN` | Outbox. Stays the default until Meta approves the templates. |
| `EmailProvider` | `EMAIL_PROVIDER=mock\|smtp` | SMTP via nodemailer (Mailpit locally, SES/Postmark later) | `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASS`, `EMAIL_FROM` | Last 200 messages in memory. |
| `PaymentProvider` | `PAYMENT_PROVIDER=mock\|razorpay` | Razorpay Orders, Payments, Refunds, Route (linked accounts, transfers), webhook signature (fetch-based) | `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, `RAZORPAY_WEBHOOK_SECRET` | `order_mock_*` ids; HMAC with `MOCK_PAYMENT_SECRET`. `POST /v1/dev/payments/checkout {providerOrderId, outcome?, deliverWebhook?}` simulates checkout and the `payment.captured` webhook. Amounts ending in 13 paise fail. Refunds complete immediately unless `holdRefunds` is set (then a `refund.processed` webhook finishes them). |
| `StorageProvider` | `STORAGE_PROVIDER=mock\|s3` | S3-compatible (Cloudflare R2 in prod, MinIO locally) | `S3_ENDPOINT`, `S3_REGION`, `S3_ACCESS_KEY_ID`, `S3_SECRET_ACCESS_KEY`, `S3_BUCKET_PUBLIC`, `S3_BUCKET_PRIVATE`, `MEDIA_PUBLIC_BASE_URL` | In memory, with HMAC-signed URLs served by `/v1/dev/storage` (lost on restart). |
| `VideoProvider` | `VIDEO_PROVIDER=mock\|cloudflare_stream\|mux` | Cloudflare Stream (copy from URL) / Mux (asset from URL, public playback) | `CF_STREAM_ACCOUNT_ID`, `CF_STREAM_API_TOKEN`, `CF_STREAM_WEBHOOK_SECRET` / `MUX_TOKEN_ID`, `MUX_TOKEN_SECRET`, `MUX_WEBHOOK_SECRET` | Ready immediately, playing the uploaded MP4. With `holdAssets` set, finishes via a webhook signed with `MOCK_VIDEO_SECRET` (`x-mock-signature`). |
| `MapsProvider` | `MAPS_PROVIDER=mock\|google` | Google Routes API `computeRoutes` (fare + polyline), Places API (New) autocomplete/details, Geocoding (reverse) | `GOOGLE_MAPS_API_KEY` (server); Android Maps SDK key = CI secret `MAPS_API_KEY` (build-time `--dart-define=GOOGLE_MAPS`) | Haversine × 1.3 road factor, 25 km/h. |
| `LlmProvider` | `LLM_PROVIDER=mock\|anthropic\|gemini` | Claude Messages API via `@anthropic-ai/sdk`: adaptive thinking, effort, strict tools, structured output, server-side refusal fallback (ADR-0015) | `ANTHROPIC_API_KEY`, `LLM_MODEL_DEFAULT` (`claude-opus-5-5`), `LLM_MODEL_CHEAP` (`claude-haiku-5-5`) | Recognises the `[task:…]` tag of each AI prompt: classifier (off-topic regex), moderation (blocklist), summaries, chat (calls `get_aarti_schedule` for aarti questions, cites `[1]`), planner (keeps every candidate). |
| `LlmProvider` (Gemini) | `LLM_PROVIDER=gemini` | Google Gemini `generateContent` REST API (function calling, `responseJsonSchema`, SSE streaming), no SDK | `GEMINI_API_KEY` (Google AI Studio), `GEMINI_MODEL_DEFAULT` (`gemini-3-flash-preview`), `GEMINI_MODEL_CHEAP` (`gemini-3.1-flash-lite`) | Same mock as above. |
| `EmbeddingProvider` | `EMBEDDING_PROVIDER=mock\|openai` | OpenAI `text-embedding-3-small`, 1536-d | `OPENAI_API_KEY`, `EMBEDDING_MODEL`, `EMBEDDING_DIMENSIONS=1536` | Bag-of-words hashed to 1536-d unit vectors: texts that share words are close. |
| `SpeechToTextProvider` | `STT_PROVIDER=mock\|google` | Google Cloud Speech-to-Text v1 (`hi-IN`, alternative `en-IN`) | `GOOGLE_CLOUD_API_KEY` | Returns "Banke Bihari mandir kab khulta hai?", or the text after `TRANSCRIPT:` inside the audio bytes (tests). |
| `TextToSpeechProvider` | `TTS_PROVIDER=mock\|google\|elevenlabs` | Google Cloud Text-to-Speech v1, or ElevenLabs (`eleven_multilingual_v2`, human voice); MP3, cached per text | `GOOGLE_CLOUD_API_KEY`, or `ELEVENLABS_API_KEY` + `ELEVENLABS_VOICE_ID` (+ optional `ELEVENLABS_VOICE_ID_HI`, `ELEVENLABS_MODEL`) | Short silent MP3. |
| `VoiceAgentProvider` | `ELEVENLABS_AGENT_ID` set | ElevenLabs Agents conversation token (`/v1/convai/conversation/token`) for the live call | `ELEVENLABS_API_KEY` + `ELEVENLABS_AGENT_ID` | Off: `liveAgent=false`, session route returns 503. AI Pandit Ji uses `ELEVENLABS_PANDIT_AGENT_ID` (`agent: "pandit"` on the session route, `panditAgent` in voice/config). |
| Website voice widget | `NEXT_PUBLIC_ELEVENLABS_AGENT_ID` (apps/website) | ElevenLabs `<elevenlabs-convai>` embed (`@elevenlabs/convai-widget-embed`), public agent with auth off | Agent id only (public, not a secret) | Falls back to the TirthNow Guide agent id. The AI Pandit Ji tab uses `NEXT_PUBLIC_ELEVENLABS_PANDIT_AGENT_ID` (falls back to the Pandit agent id; empty hides the tabs). |
| `VisionProvider` | `VISION_PROVIDER=mock\|google` | Google Cloud Vision v1 `LANDMARK_DETECTION` | `GOOGLE_CLOUD_API_KEY` | Always "Banke Bihari Temple" at 0.42; the API combines it with the photo location. |
| `ModerationProvider` | `MODERATION_PROVIDER=mock\|llm` | Cheap Claude model with a JSON schema; fails open | (LLM vars) | Small word blocklist + phone numbers / link farms as spam. |
| `WeatherProvider` | `WEATHER_PROVIDER=mock\|openweather` | OpenWeather current + 5-day/3-hour forecast (free tier), aggregated per IST day | `OPENWEATHER_API_KEY` | Monthly climate normals for Mathura–Vrindavan (hot in May, fog in Jan). |
| `CrowdProvider` | `CROWD_PROVIDER=mock\|besttime` | BestTime.app live / forecast busyness per temple (built on Google Maps popular times; Google has no official busyness API). Cached `CROWD_CACHE_SECONDS` | `BESTTIME_API_KEY_PRIVATE` | Typical Braj temple day curve (morning darshan, sandhya aarti peak) scaled by the temple's admin crowd level. |
| `TransitProvider` | `TRANSIT_PROVIDER=mock` | Partner API (TBD, ADR-0012) | TBD | Static timetable around Braj with running days and IRCTC deep links. |
| Error tracking | `SENTRY_DSN` (empty = disabled) | Sentry | `SENTRY_DSN`, `SENTRY_ENVIRONMENT`, `SENTRY_TRACES_SAMPLE_RATE` | Disabled (wired in Phase 6). |

### Client-side keys

Clients only ever hold **publishable/restricted** keys:

| Client | Keys |
|---|---|
| Mobile | Firebase config (`google-services.json`, `GoogleService-Info.plist`), Google Maps SDK key (restricted to app signature/bundle id), Razorpay `key_id` (returned by API per order), Sentry DSN |
| Portals | `NEXT_PUBLIC_API_BASE_URL` (API origin, no `/v1`; vendor portal uses it today), `NEXT_PUBLIC_SENTRY_DSN`, `NEXT_PUBLIC_GOOGLE_MAPS_KEY` (HTTP-referrer restricted) |

Secrets (Razorpay secret, LLM and embedding keys, MSG91, Google API key) live only in
the API's environment.

### Mobile app adapters (Phase 3)

The Flutter app follows the same pattern on the client (ADR-0017), selected at build
time with `--dart-define` (no secrets are compiled in):

| Capability | Interface | Real | Mock (default) | Switch |
|---|---|---|---|---|
| Identity | `IdentityProvider` | Firebase Auth phone OTP / anonymous | mints `mock:<uid>:<phone>` tokens; OTP `123456` | `AUTH_PROVIDER=firebase` |
| Payment checkout | `PaymentCheckout` | `razorpay_flutter` | test sheet → `POST /v1/dev/payments/checkout` (non-production API, `PAYMENT_PROVIDER=mock`) | `PAYMENT_PROVIDER=razorpay`, `RAZORPAY_KEY_ID` |
| Location | `LocationService` | geolocator (falls back to an approximate Vrindavan fix, accuracy 5 km, when GPS is off) | — | — |

Other build-time setting: `API_BASE_URL` (API origin without `/v1`).

### Webhooks

| Source | Endpoint | Verification |
|---|---|---|
| Razorpay | `POST /v1/payments/webhooks/razorpay` | HMAC-SHA256 of raw body with `RAZORPAY_WEBHOOK_SECRET`, header `X-Razorpay-Signature` |
| Mock payments | `POST /v1/payments/webhooks/mock` | HMAC-SHA256 of raw body with `MOCK_PAYMENT_SECRET`, header `x-mock-signature` |
| Cloudflare Stream | `POST /v1/reels/webhooks/video` | `Webhook-Signature: time=…,sig1=…` = HMAC-SHA256(`CF_STREAM_WEBHOOK_SECRET`, `time.body`), ≤ 5 min old |
| Mux | `POST /v1/reels/webhooks/video` | `mux-signature: t=…,v1=…` = HMAC-SHA256(`MUX_WEBHOOK_SECRET`, `t.body`), ≤ 5 min old |
| Mock video | `POST /v1/reels/webhooks/video` | `x-mock-signature` = HMAC of raw body with `MOCK_VIDEO_SECRET` |

Webhooks with an invalid signature are rejected with 401 `WEBHOOK_SIGNATURE_INVALID` and
nothing is stored. Delivery-report webhooks for MSG91 and WhatsApp are planned for Phase 6.

Raw bodies are preserved for these routes (Nest `rawBody: true`).

## Website app downloads

| Env | Used by | Notes |
|---|---|---|
| `NEXT_PUBLIC_APK_URL` | apps/website | "Download the app" link. Default: `…/releases/latest/download/tirthnow.apk`, published by `.github/workflows/mobile-apk.yml`. The repository must be public for visitors to download it, or point this at another host. |
| `NEXT_PUBLIC_PLAY_URL` | apps/website | Google Play listing; the button shows "Coming soon" while empty. |
| `NEXT_PUBLIC_APPSTORE_URL` | apps/website | App Store listing; "Coming soon" while empty. |

## Checkout pricing and vendor approval (ADR-0021)

| Variable | Default | Meaning |
|---|---|---|
| `PRICING_MODEL` | `v2` | `v2` = base + GST + platform fee; `commission` = ADR-0010 |
| `SALE_GST_BPS` | `1800` | GST added on the vendor's base price (basis points) |
| `PLATFORM_FEE_BPS` | `500` | Platform charge added on the base price (basis points) |
| `SUPPORT_CONTACT` | `support@tirthnow.example` | Support phone/email printed in booking, pickup and drop messages |
| `VENDOR_AUTO_APPROVE` | `true` | List vendors on KYC submit until the admin panel can approve them |

## Release content switches (Dec 2026)

| Setting | Where | Default | Release value | Effect |
|---|---|---|---|---|
| `SEED_DEMO_CONTENT` | API env (seed) | `true` | `false` | Skips and unpublishes the Brijya catalogue, the demo creator's reels (non-commercial voice-over) and the demo pilgrim account |
| `DEMO_CONTENT` | `--dart-define` (customer app) | `true` | `false` | Hides sample pilgrims and crowd counts, the People demo list and the aarti recitations |

Legal texts live in `docs/legal/legal.json` with operator details in `docs/legal/operator.json`; run
`node apps/mobile/tool/gen_legal.mjs` to regenerate the app (`features/legal/legal_texts.dart`) and the
website (`apps/website/lib/legal.ts`, pages under `/legal/<doc>/`).

## Rewards (TirthNow coins)

| Env | Default | Meaning |
|---|---|---|
| `REWARD_SIGNUP_COINS` | 50 | Welcome bonus for a registered (non-guest) user, given once |
| `REWARD_DAILY_COINS` | 5 | Daily check-in, once per India day |
| `REWARD_STREAK_BONUS_COINS` | 20 | Extra coins on every 7th consecutive check-in |
| `REWARD_REFERRER_COINS` | 100 | To the inviter when a friend applies their code |
| `REWARD_REFEREE_COINS` | 50 | To the new user who applies a code |
| `REWARD_REFERRAL_WINDOW_DAYS` | 7 | How long after sign-up a code can be applied |
| `REWARD_COIN_VALUE_PAISE` | 1 | Value of one coin at checkout; coins pay at most the platform fee |

Coins cannot yet be spent at checkout; redemption needs a rule for coin value and a ledger entry funded by the platform (see CLIENT_SETUP_TODO).


## Guide chat on ElevenLabs (Dec 2026)

`LLM_PROVIDER=elevenlabs` runs the Tirth Guide chat through a text-only ElevenLabs agent (`ELEVENLABS_TEXT_AGENT_ID`, uses `ELEVENLABS_API_KEY`), so no Gemini key is needed. The server sends its own system prompt and sources as a prompt override on each question; tool calls are not used (aarti times only from the sources). Agent: "TirthNow Text Guide (API)", Gemini 3.5 Flash inside ElevenLabs, prompt and text-only overrides allowed.

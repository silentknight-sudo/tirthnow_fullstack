# CLAUDE.md — conventions for working on Tirth Now

Read `docs/ARCHITECTURE.md`, `docs/DATA_MODEL.md` and `docs/adr/` before making
structural changes. Keep this file updated as phases land.

## Project status

| Phase | Scope | Status |
|---|---|---|
| 0 | Architecture docs, ERD, ADRs, repo tree | Done |
| 1 | Foundation: monorepo wiring, docker-compose, NestJS skeleton, Prisma schema + seed, auth, CI | Done |
| 2 | Backend modules (all 16 modules, 227 routes, realtime, workers) | Done |
| 3 | Mobile app (Flutter): auth, home, temples + aarti, bookings + payments, SOS, notifications, reels, AI guide + planner | Done |
| 4 | Vendor portal (Next.js static, typed API client, Playwright) | Done |
| 5 | Admin portal (KYC, orders, payouts, SOS, moderation, aarti, users, settings; GitHub Pages) | In progress |
| 6 | Hardening & release | Not started |

## Repo map

```
apps/api              NestJS modular monolith (HTTP + worker entrypoints)
apps/mobile           Flutter app
apps/vendor-portal    Next.js 14 static export (partner portal)
apps/admin-portal     Next.js 14
apps/website          Marketing site (Next.js static export, framer-motion scroll motion)
packages/shared-types TS types + Zod schemas (shared with API and portals)
packages/api-client   openapi-typescript schema + openapi-fetch client for portals
packages/ui           Shared React components + Tailwind preset
packages/config       eslint / tsconfig / prettier presets
infra/docker          docker-compose + Dockerfiles
infra/ci              CI helper scripts (workflows themselves live in .github/workflows)
docs/                 Architecture, data model, API, integrations, ADRs
```

## API module map

identity · catalog · files · vendors · inventory · orders · payments · reviews ·
reels · ai · safety · notifications · weather · transit · trips · rewards · realtime · admin —
plus `core/` (config, prisma, logging, http, auth, idempotency, queue, cache,
providers). Ownership table: `docs/ARCHITECTURE.md` §2.

## Commands

```
cp .env.example .env
pnpm install                 # also runs prisma generate
pnpm setup                   # infra up + migrate + seed (first time)
pnpm dev                     # turbo: api (+ portals later)
pnpm lint | pnpm typecheck | pnpm test | pnpm build
pnpm test:e2e                # API e2e against DATABASE_URL_TEST + Redis db 15
pnpm format                  # prettier

pnpm db:migrate:new <name>   # create (via migrate diff, no prompts) + apply + generate; strips rx_ drops (ADR-0008)
pnpm --filter @tirth-now/api db:check   # CI: migrations in sync with schema.prisma
pnpm --filter @tirth-now/api db:deploy  # apply migrations
pnpm db:seed                 # idempotent local seed
pnpm --filter @tirth-now/api start:worker   # worker process (after build)
pnpm --filter @tirth-now/api openapi:export   # API → packages/api-client/openapi.json
cd apps/mobile && node tool/gen_api_models.mjs  # → lib/core/api/api_models.dart (committed)
cd apps/mobile && flutter run                   # mock auth (OTP 123456) + mock payments
cd apps/mobile && flutter analyze && flutter test
cd apps/mobile && flutter test test/contract --dart-define=API_CONTRACT_URL=http://localhost:4000
pnpm --filter @tirth-now/api-client generate      # openapi.json → typed portal client
pnpm --filter @tirth-now/vendor-portal dev        # partner portal on :3001
pnpm --filter @tirth-now/vendor-portal e2e        # Playwright (built portal + seeded API)
```

Do not use plain `prisma migrate dev` to create migrations (it will offer to drop `rx_` indexes).
`prisma migrate reset` is guarded against AI agents; reset a scratch DB with `dropdb`/`createdb` + `db:deploy`.

## Hard rules

- **TypeScript strict, no `any`** (use `unknown` + narrowing). Dart: strict analysis options.
- **Validate every input**: class-validator DTOs in the API (`whitelist`, `forbidNonWhitelisted`), Zod in portals, form validators in Flutter.
- **Money = integer paise** (`*_paise`). Never floats. Format only at the edge.
- **Time = UTC `timestamptz`**; convert to `Asia/Kolkata` only for display. Aarti times are local wall-clock + RRULE, expanded by catalog service.
- **External calls only via `core/providers/*` interfaces**, each with real + mock adapter, selected by `<X>_PROVIDER` env. Never import a vendor SDK in a module.
- **Idempotency-Key** required on payment, booking (order create/cancel), refund, payout approval and SOS endpoints.
- **Module boundaries**: import other modules only through their `index.ts` facade. A module owns its tables.
- **Order status** changes only via `OrdersService.transition()`.
- **No secrets in code or clients.** Add every new env var to `.env.example` and `docs/INTEGRATIONS.md`. Anything needing a real account → `docs/CLIENT_SETUP_TODO.md`.
- **AI never invents aarti times** — they come from the DB via tool calls.
- New decision not covered by docs → simplest robust option + new ADR in `docs/adr/` (copy `0000-template.md`).

## How the API is put together (Phase 1)

- Entry points: `src/main.ts` (HTTP) and `src/worker.ts` (worker). Both call `loadDotEnv()` (root `.env`) then `loadConfig()` (Zod, `src/core/config/env.schema.ts`). New env var → schema + `AppConfig` + `.env.example`.
- `configureApp()` in `src/app.setup.ts` applies helmet, CORS, `/v1` prefix (except `/healthz`, `/readyz`), validation pipe, error filter and Swagger — reuse it in e2e tests via `test/helpers.ts#createTestApp`.
- Global guard order: `ThrottlerGuard` → `JwtAuthGuard` → `RolesGuard`. Every route needs a token unless marked `@Public()`. Use `@Roles(...)`, `@NoGuests()`, `@CurrentUser()` from `src/core/auth`. `super_admin` implies `admin`; `vendor_owner` implies `vendor_staff`.
- Auth routes use `@AuthThrottle()` (stricter `THROTTLE_AUTH_PER_MIN` bucket).
- Throw `AppException` (codes from `@tirth-now/shared-types`) for client-facing errors; anything else becomes a 500 `INTERNAL`.
- Providers: interface + DI token + `mock.adapter.ts` + real adapter + module choosing by config, wrapped in `callWithPolicy()` (timeout/retry). Register in `src/core/providers/providers.module.ts`. Lint blocks vendor SDK imports outside `src/core/providers`.
- Lint rule `tn/module-boundaries` blocks deep imports across `src/modules/*` and any `core → modules` import.
- Seed data uses deterministic UUIDs (`sid('kind:key')`) so re-running updates in place.

## How the Phase 2 modules fit

- Cross-module reactions go through domain events (`order.*`, `payment.*`, `refund.*`, `payout.*`, `vendor.*`, `sos.*`, `reel.published`, `review.flagged`, `media.uploaded|rejected`, `catalog.aarti_changed`). Listeners must never throw into the emitter (wrap and log).
- Payments: double-entry ledger (ADR-0009), commission + GST on commission (ADR-0010), payouts (ADR-0011). Every new money flow posts to the ledger and gets a balanced-ledger assertion in e2e.
- Realtime: never import the realtime module; emit a domain event and map it in `realtime/listeners`. All emits go through `RealtimePublisher` (Redis emitter), so workers can publish (ADR-0013).
- Notifications: add a template in `notifications/templates.ts` (en + hi, declare variables) and call `NotificationsFacade.notifyUsers()`; categories map to user preferences.
- Periodic work: `MaintenanceRegistry.registerRecurring(name, everyMs, fn)` (runs on the maintenance queue in the worker); daily clean-ups use `register()`.
- AI: system prompts start with `[task:<name>]` (the mock LLM dispatches on it). Aarti times only via `get_aarti_schedule` / the planner's DB candidates (ADR-0015). Models: `LLM_MODEL_DEFAULT` / `LLM_MODEL_CHEAP`.
- Mock-only test helpers: `MockPaymentAdapter.holdRefunds`, `MockVideoAdapter.holdAssets`, `MockSmsAdapter.rejectNumbers`, `MockLlmAdapter.calls`; Socket.IO helpers `connectSocket` / `subscribeRoom` / `nextEvent` in `test/helpers.ts`.

## How the mobile app fits (Phase 3)

- Read ADR-0017 first. Riverpod 3 (no codegen), go_router `StatefulShellRoute` (Home, Temples, Book, Guide, Profile); `/sos` works signed out.
- Never hand-write API types: change the API, run `openapi:export`, then `tool/gen_api_models.mjs`. CI fails if either is stale.
- All HTTP goes through `ApiClient` (`core/api/api_client.dart`): `/v1` prefix, `Accept-Language`, bearer token, single shared refresh on 401. Pass `idempotencyKey: ApiClient.newIdempotencyKey()` for orders, payment verify, cancel and SOS — one key per user tap.
- Client-side providers mirror the API pattern: `IdentityProvider` (mock | firebase) and `PaymentCheckout` (mock | razorpay), chosen by `--dart-define`. Mock OTP is `123456`; mock checkout calls the API's dev checkout.
- Every UI string lives in `lib/l10n/app_en.arb` + `app_hi.arb`; run `flutter gen-l10n`. Money via `formatRupees(paise)`, times via `formatIstTime` (IST for display only).
- Aarti times are shown exactly as the API returns them; the app never computes or estimates them.
- Guests can browse, chat with the guide and use SOS; bookings, reviews, reminders and the planner call `requireSignedIn()`.
- Theme tokens in `core/theme/app_theme.dart` (`TnColors`: navy, accent/saffron on warm white, ADR-0018), same palette as the website; fonts bundled in `assets/fonts`.
- Installable APK: `.github/workflows/mobile-apk.yml` (repo variable `MOBILE_API_BASE_URL` sets the API origin).

## Legal and release switches (Dec 2026)

- Policies: `docs/legal/legal.json` + `operator.json` → `node apps/mobile/tool/gen_legal.mjs` writes `features/legal/legal_texts.dart` and `apps/website/lib/legal.ts`. App routes `/legal`, `/legal/:doc`; website `/legal/<doc>/`. Never hand-edit the generated files.
- Disclaimers use `Disclaimer` from `features/legal/legal_screens.dart` (SOS, temple, pandit); trip sharing shows a location disclosure dialog first.
- `kDemoContent` (`--dart-define=DEMO_CONTENT`) and `SEED_DEMO_CONTENT` strip demo and not-yet-licensed content for release.
- Store compliance: food categories (`prasad_bhog`, `panchagavya`) need an FSSAI KYC document (can be added to a live vendor); `morpankh_braj` needs `wildlifeDeclaration: true`.

## Deployment

- API demo on Render via `render.yaml` (Blueprint; all resources in one region). Guide: `docs/DEPLOY_RENDER.md`.
- Client-facing status docs: `docs/PROGRESS_BRIEF.pdf`, `docs/PROJECT_STATUS.pdf`, `docs/CLIENT_REQUIREMENTS.pdf`.

## Trips, family tracking and content (client brief, Nov 2026)

- `trips` module: start/end trip (push + in-app `trip_started` / `trip_ended`), history, `/t/:token` tracking link (outside `/v1`), family groups with join codes. Location is stored only while the traveller shares it, and a group sees it only if the member also consented for that group.
- App: My Trips (`/trips`), Family (`/trips/family`), Aarti lyrics + audio (`assets/aarti`, `/aarti`), Pooja Items (`/pooja`), Live crowd (`/crowd`; `/people` redirects there), Edit profile (`/account/edit`). Bottom bar: Home · AI Guide · Reels · My Trips · Profile (QR scan removed; photo scan stays in the Guide). The centre button is Create Profile until the user has a creator profile (`hasCreatorProfileProvider`: a username); `/reels` and `/reels/new` show the create flow until then.
- Home glance cards (Live crowd · Aarti · My Trip) are compact, 80 px tall: icon + title + one line.
- Home: the banner tab chips are replaced by the jaap banner (`home/presentation/chant_banner.dart`): Radhe Radhe / Ram tabs with community totals (`GET/POST /v1/chants/community[/:key]`, table `community_chants`, goal 1M, batched every 10 chants / 15 s / on Stop), your total and today's count from the jaap store (`radhe-radhe`, `ram-ram`); navy theme, compact. Start chants aloud with `flutter_tts` and counts each recitation (a 1.5 s timer takes over if the device has no voice); music-player controls: ⏮ ⏯ ⏭ (+ Stop while running) step through all 16 catalogue chants as a playlist (swipe the art too); Radhe Radhe and Siya Ram (id `ram-ram`, sung "Siya Ram Jai Ram Jai Jai Ram" by a female voice) play looping kirtan tracks (ElevenLabs Music, `assets/jaap/`, cue times in `chant/data/jaap_music.dart` drive the count); other chants use `flutter_tts`; the pill above the art names only the chant that is playing (with the community total for Radhe/Ram, which alone feed it). Banners still auto-slide.
- Splash: warm saffron gradient (no photo), animated logo (elastic scale + glow), tagline slides up, then a pranam image (`assets/images/pranam.png`, puja-style female hands with kalava, diya, marigold and tulsi; ElevenLabs Seedream) (with marigold petals falling onto it, `_PetalsPainter`) and "राधे राधे" pop in while a deep female lofi "Radhe-Radhe!" (`assets/audio/radhe_welcome.mp3`, ElevenLabs voice Reva, pitched down, lowpass, light crush, echo and vinyl hiss via ffmpeg) plays once per launch; hold 3.2 s.
- Find Temples Near Me (`/nearby`, replaced the Yatra Journey; `/journey` redirects): GPS (Vrindavan fallback) → `GET /v1/temples?lat&lng&radiusKm=50`, cards with distance, 3-band crowd and Google Maps directions.
- Human voice: `TTS_PROVIDER=elevenlabs` (`core/providers/speech/elevenlabs.adapter.ts`); public `GET /v1/ai/voice/config` → `humanVoice`. Then the Guide plays `POST /v1/ai/voice/speak` MP3s (cached per text) and fall back to `flutter_tts`; jaap counters always use `flutter_tts`.
- Live voice call: ElevenLabs agent (`ELEVENLABS_AGENT_ID` + `ELEVENLABS_API_KEY`; Indian female voice, Gemini Flash, eager turn-taking). `POST /v1/ai/voice/agent-session` (signed-in, uses AI quota) returns a short-lived token via `VOICE_AGENT_PROVIDER`; `voice/config` → `liveAgent`. The call is built into the Tirth AI screen: a Chat | Talk live switch under the header shows `GuideCallScreen(onClose:)` in place of the chat (`elevenlabs_agents` SDK); `/guide/call` still opens it full screen. Agent prompt lives in the ElevenLabs dashboard (all-India + UP knowledge, Hindi/Hinglish/English/Tamil, recommends downloading the app). Website: `components/TalkGuide.tsx` section (#talk, after AI Guide) loads the ElevenLabs widget (`NEXT_PUBLIC_ELEVENLABS_AGENT_ID`, widget bottom-left, Download FAB bottom-right).
- AI Guide covers all of India offline: `ai/data/india-temples.ts` (major tirthas: place, deity, about, how to reach by air / train / road, best time; no aarti times) plus `ai/data/up-temples.ts` (about 38 Uttar Pradesh temples) is searched by `ai/services/local-guide.ts` and added to the SOURCES for every question; the mock LLM speaks the first source, and if the real LLM fails the answer comes from the local guide (`model: local-guide`).
- Answer language: `replyLang` on `POST …/messages` (en, hi, mr, gu, bn, pa, ta, te, kn, ml, or; `REPLY_LANGS`) asks the model to answer in that language; the app's translate pill in the Guide header picks it, and speech/STT follow it (server voice for en/hi, phone voice for the rest). The offline local guide still answers in English.
- AI Guide voice: tap or hold the mic, spoken replies after voice questions, play/pause/stop, and `POST /v1/ai/voice/translate` to hear answers in Hindi or English.

## Rewards wallet (Dec 2026)

- `rewards` module owns `reward_accounts`, `reward_transactions` (unique `(user, kind, ref)` = each reward once) and `referrals`. `GET /v1/rewards/me`, `POST /v1/rewards/check-in` (once per IST day, streak bonus every 7th day), `POST /v1/rewards/referral` (new users, within `REWARD_REFERRAL_WINDOW_DAYS`). Welcome bonus is credited on the first wallet read by a non-guest. Amounts from `REWARD_*` env.
- App: `/wallet` (`features/rewards`), coin chip in the Home header (red dot until today's check-in), Profile → Wallet & rewards. Checkout: `useCoins` on order create spends coins (1 coin = `REWARD_COIN_VALUE_PAISE`, default 1 paisa) against the platform fee only, so vendor share and GST are unchanged; coins come back on cancel (`RewardsFacade`). The app asks in `placeOrder` when the wallet has coins.

## Checkout pricing, Temple Store and vendor onboarding (Nov 2026)

- Read ADR-0021. New orders: `total = base − coupon + GST (SALE_GST_BPS) + platform fee (PLATFORM_FEE_BPS)`; pure maths in `core/pricing`. The platform keeps the fee, the vendor gets the rest. `PRICING_MODEL=commission` keeps ADR-0010 (older e2e suites run with it; `store.e2e-spec` runs v2).
- Temple Store: `products` + order type `product` (one store per order, stock held/released). Coupons are per vendor (`/vendors/:vid/coupons`), previewed with `POST /v1/store/quote`.
- Stay: `hotels.kind` = hotel | dharamshala (`GET /v1/hotels?kind=`). Cabs: `bike` class added.
- `VENDOR_AUTO_APPROVE=true` (default until the admin panel) lists a vendor as soon as its KYC is submitted; `false` = admin approval, the vendor app shows "waiting".
- Vendor dashboard data: `GET /v1/vendors/:vid/analytics?days=7|30|90`.

## Client round: store catalogue, temple page, aarti push, planner (26 Nov 2026)

- Store categories = the client's master catalogue (`inventory/store-catalogue.ts`): 21 categories (incl. `chadhava`) + `other`, optional `subcategory` on products (must belong to the category). `GET /v1/store/categories` returns the whole catalogue (names en/hi, sub-categories, example items, live counts); apps read names from it, never hard-code them.
- Temple `facts` (built, famousFor, highlights, visitorsPerYear, prohibited) from `temples.facts_i18n`; seed in `prisma/seed/temple-facts.ts`. The temple page shows only the next aarti (no multi-day list — the product is live) and a Prohibited list instead of dress code.
- Aarti start push: `PUT/DELETE /v1/aarti-alerts/:templeId`; `AartiLiveService` (recurring 1 min) pushes `aarti_live` to temple followers and that aarti's reminder holders, once per occurrence (Redis claim).
- Planner: every stop gets a description (model note → temple facts → defaults), and each night except the last gets a `stay` item (cheapest listed hotel, dharamshala as the budget option, via `InventoryFacade.stayOptions`). PDF has arrival/departure/local-travel cards.
- Mathura mandir guide (Dec 2026): `prisma/seed/mathura-guide.ts` gives 10 Mathura temples their about text (en/hi history, address, deity/festival facts) and adds 5 temples without aarti times (Rangeshwar, Gayatri Tapobhumi, Dirgh Vishnu, Adi Varah, Kali Mata Cantt); photos from the guide in `apps/mobile/assets/images/temples/`.
- Brijya catalogue: store vendor `brijya` (brijya.owner@ / +919876500066) with 618 seeded poshak and murti products (`prisma/seed/brijya-catalogue.ts`, images `assets/demo-reels/products/brijya/`). `GET /v1/store/products` takes `limit` (≤1000, default 100) and `offset`; the app loads the whole catalogue.
- Cabs: pickup defaults to GPS; drop is searched among temples and popular places (free-text address needs a maps key, CLIENT_SETUP_TODO).

## Pandit Ji (26 Nov 2026)

- Pandit services are experiences: vendor type `pandit`, kinds `puja`, `path`, `jyotish` (Indian/Vedic astrology, kundli), `palmistry`, `astrology` (`PANDIT_KINDS`). `GET /v1/experiences?group=pandit|experiences` splits them from darshan/boat rides; responses carry `vendorName`.
- Booking = experience order with optional `mode` (at_home | at_temple | online), `address` (required for at_home) and `notes` (sankalp / birth details), kept in `orders.details.experience`. Seed: two demo pandits, 11 services, one family per slot.
- App: `/pandit` (search, how-it-works, category circles, "Our pandits", service cards) and `/pandit/:id` (3 steps: when → where → details + price summary → `placeOrder`); 5th home banner "Pandit Ji" and a Quick access button. Images in `assets/images/pandit/` (Canva).
- Pandit profile: `vendors.profile` JSON via `panditProfile` on vendor create/update (`PanditProfileDto`: experienceYears, languages, specialities, sampradaya, about, homeVisits, videoConsults). Experience responses carry `pandit` (that profile) and `displayPricePaise` (what the pilgrim pays). Where-options in the app follow homeVisits/videoConsults.
- Vendor portal: onboarding has a "Pandit Ji" type with a second "Pandit profile" step; Listings shows "Pandit Ji services" with templates (dakshina wording, one family per slot, 24 h free cancellation); Business & KYC has a Pandit Ji profile card.

## Partner app (apps/vendor_app, Nov 2026)

- Flutter app for vendors (the web vendor portal stays for desktop). Same core as `apps/mobile` (ApiClient, session, theme); models come from the same generator (`gen_api_models.mjs` writes both apps).
- Flow: OTP login → choose service (cab, hotel, dharamshala, restaurant, store, pandit, experience) → business details (+ Pandit Ji profile for pandits) → KYC + bank → waiting / dashboard. Router stage logic in `core/router.dart` (`partnerStage`).
- Pandit Ji: `features/pandit` (profile editor reused in onboarding and Account, services list with templates, open dates & times sheet); order cards show when / where / sankalp notes from `details.experience`.
- Listings per service type in `features/listings`; every price field shows the pilgrim price (`customerPrice`: +18% GST +5% fee). Coupons, reviews with replies, analytics dashboard.
- Experiences (boat rides, darshan tours, parikrama guides, cooking, workshops) reuse the Pandit Ji listing screen with `experienceKinds` and their own templates (`kindsFor(vendor)`). Account → Business documents (`onboarding/documents_screen.dart`) shows KYC status and lets a live store/restaurant add its FSSAI licence.
- Splash = the pilgrim app's (`features/splash/splash_screen.dart`: logo, pranam + petals, "राधे राधे" sound from `assets/audio/radhe_welcome.mp3`), held 3.2 s via `splashDoneProvider` in `partnerStage`. Register asks for the partner's name and saves it with `PATCH /v1/me` after OTP. Dashboard shows a "Get your first booking" checklist until the first order; `EmptyState` takes `hint` + `actionLabel`/`onAction`.
- Online KYC options and the accounts they need: `docs/CLIENT_SETUP_TODO.md`. Image sources: `docs/IMAGE_CREDITS.md`.

## Admin panel (apps/admin-portal, Nov 2026)

- Static Next.js export like the vendor portal; dev on :3004. Hosted on GitHub Pages by `.github/workflows/admin-pages.yml` (`NEXT_PUBLIC_BASE_PATH=/<repo>`); the API must allow `https://<owner>.github.io` in `CORS_ORIGINS`. The same workflow publishes the vendor portal at `/<repo>/partners/` (its own `NEXT_PUBLIC_BASE_PATH`; image paths use that prefix).
- Admin responses the OpenAPI document leaves untyped are described in `lib/types.ts` and read with `as<T>()`; payment, refund, cancel, payout and broadcast calls send `idem()` keys.
- Keep list `limit` ≤ 50 (API maximum).

## How the vendor portal fits (Phase 4)

- Read ADR-0019. Static export (`out/`), client components + TanStack Query; detail pages take `?id=`.
- All calls via `api` from `lib/api.ts` (`@tirth-now/api-client`): `api.GET('/v1/...', { params })`, typed from `src/schema.ts`. Never hand-write request/response types; regenerate with `pnpm --filter @tirth-now/api-client generate` after `openapi:export`.
- Forms: React Hook Form + Zod, rules mirror the API DTOs (`lib/validation.ts`). Money typed in rupees → `toPaise()`; display with `rupees()`. Times shown in IST (`lib/format.ts`).
- Gate UI with `useVendor().can('<permission>')`; the API enforces the same.
- `pnpm --filter @tirth-now/vendor-portal e2e` runs Playwright against the built portal on :3001 and a seeded API on :4000.

## Naming

- DB: snake_case plural tables, snake_case columns; Prisma models PascalCase singular with `@@map`.
- API paths: kebab-case plural nouns, `/v1` prefix. JSON fields camelCase.
- Error codes: `UPPER_SNAKE`, namespaced (`ORDER_INVALID_TRANSITION`, `AUTH_REFRESH_REUSED`), defined in `@tirth-now/shared-types`.
- Queue names: `<module>` with job names `<verb>-<noun>`.
- Events: `<entity>.<past-tense>` e.g. `order.confirmed`, `payment.captured`.
- Flutter: `lib/features/<feature>/{data,presentation}`; no build_runner. API models are generated from OpenAPI into `lib/core/api/api_models.dart` and committed (ADR-0017).

## Testing

- API: Jest unit tests in `__tests__/*.spec.ts` next to code; e2e (`test/*.e2e-spec.ts`) with Supertest against `DATABASE_URL_TEST`, migrated once in global setup and truncated (except `roles`) via `resetState()`. Redis uses DB 15. All providers mocked; read sent emails from `MockEmailAdapter.outbox`.
- Portals: Playwright against API with mocks.
- Mobile: unit + widget tests (`flutter test`, providers overridden in `test/helpers.dart`), contract tests against a live API (`test/contract`, run in CI).

## Git

- Conventional commits (`feat(orders): …`, `fix(payments): …`, `docs: …`, `chore: …`).
- **No AI attribution anywhere**: no `Co-Authored-By` trailers, no "Generated with" lines, no claude.ai/claude.com links in commits, PRs, code or docs.
- `.claude/` is gitignored; locally `.claude/settings.json` sets `"includeCoAuthoredBy": false`.
- Run lint, typecheck and tests before every commit (Husky + lint-staged from Phase 1).

## Chadhava, Panchang and guide speed (9 Dec 2026)

- Quick access: Create Profile removed; Chadhava (`/chadhava`) and Panchang (`/panchang`) added.
- Chadhava = Temple Store category `chadhava` (subs phool_mala, bhog_prasad, chunri_shringar, deep_daan, seva_combo); demo vendor `chadhava-seva` (seeded with DEMO_CONTENT). The app orders a `product` order in `pickup` mode; temple, sankalp name, gotra and prayer go in `notes`. Art per sub-category in `assets/images/chadhava/`.
- Panchang is computed on the phone (`features/panchang/data/panchang.dart`: Meeus sun/moon, Lahiri ayanamsa, NOAA sunrise for Mathura, purnimanta month, Vikram Samvat); tested in `test/panchang`. The screen says times may differ by minutes.
- AI guide: the topic check runs alongside the answer stream (tokens are held until it passes; off-topic → refusal); knowledge search, history and count run in parallel; replies are conversational (answer first, 2-5 spoken-friendly sentences). App voice: two AudioPlayers, the next sentence is preloaded while one plays (no gaps), first clip after ~12 chars, STT pause 1.6 s, guide header/avatar use the TirthNow logo; Gemini requests send `thinkingLevel` (default `low`) so the first token comes sooner.

## Live crowd and home quick access (10 Dec 2026)

- `GET /v1/temples/crowd` (public): per temple `level` low (<35%) / moderate (35–69%) / high (≥70%), `busyPercent`, `approxPeople` (= busy % × `peakCapacity`, 600 + 1100 × crowd level) and band counts. `CrowdProvider` (`core/providers/crowd`): `CROWD_PROVIDER=mock|besttime` (BestTime.app = Google popular-times data; Google has no official busyness API), cached `CROWD_CACHE_SECONDS`.
- App `/crowd` (`features/crowd`) replaces the People screen; the Live crowd glance card shows the busiest temple and opens it.
- Quick access shows five tiles (Jaap, Chadhava, Panchang, Temples, Temple Store) and a More / Less toggle for Pandit Ji, Stays, Food, Trains, Cabs and My bookings. Reels and People tiles and the "Reels from Braj" strip are gone; the centre bar button (Create Profile / Reels) stays.

## App improvement round (10 Dec 2026)

- Crowd is shown only as High / Moderate / Low everywhere (`features/crowd/data/crowd_level.dart`: `crowdBandOf`, `liveCrowdBand` prefers the live feed); live values say Live or Estimate.
- Temple page: header image unchanged; below it a compact address row, tappable crowd strip, Directions + Share side by side, then next aarti and the alert toggle.
- Aarti library (`assets/aarti/aartis.json`): 13 aartis with `deity` (temple optional), deity art from `assets/images/chant/`, sung tracks (ElevenLabs Music, full 3-minute songs since 25 Dec 2026, AAC 64 kbps) in `assets/aarti/`. The reader highlights and scrolls to the verse being sung (time split by verse length, `Aarti.verseAt`).
- AI Guide: after a voice question in the app language, finished sentences are spoken while the answer streams (`_feedSpeech` queue; server audio prefetched per sentence, phone TTS fallback).
- Food menu items have photos: seed MediaAssets with `storageKey demo-reels/food/<key>.jpg`, served from `/demo-media/` by `restaurants.service`.

## Live aarti (16 Dec 2026)

- `/live` (`features/live`): temples' own YouTube channels (`…/live` URLs open the current stream or the channel), played in-app at `/live/:id` (`live_player_screen.dart`: webview_flutter + `embed/live_stream?channel=<UC id>` inside an iframe page with an https baseUrl, switch channels below; open-in-YouTube fallback). Home section `LiveAartiBanner` under the glance cards (navy panel: shortcut chips, "Live now" carousel, temples row, aarti-alerts card; no made-up viewer counts); temple page shows a Live action when `liveChannelForTemple(slug)` matches. Channels to verify: `docs/CLIENT_SETUP_TODO.md`.

## Trip messages and family links (11 Dec 2026)

- Templates `trip_confirmation` (order.confirmed, every order), `trip_pickup` (in_progress) and `trip_drop` (completed) — cab only for pickup/drop — go by WhatsApp + email, built only from the stored order; `SUPPORT_CONTACT` env. `trip_share_link` goes to emergency contacts the traveller picks (`POST /v1/trips/:id/share/send`).
- Consent: WhatsApp needs `notificationPrefs.whatsappUpdates === true` (opt-in), email is on unless `emailUpdates === false`. A template with `fallback: 'sms'` uses SMS when WhatsApp is not opted in or fails permanently.
- No duplicates: `notifyUsers/notifyPhones({ dedupeKey })` → unique `(dedupe_key, channel)` on `notifications`.
- Admin → Messages (`GET /v1/admin/messages`, `POST /v1/admin/messages/:id/retry`): delivery log with status, times and errors; template editing via `admin/notification-templates`.
- Tracking: the app sends location every minute, on ~30 m moves (≥20 s apart) and on resume; stale or cached fixes are never sent. `/t/:token` and the trip card say "may be out of date" after 5 min.


## Cabs like Uber / Rapido (11 Dec 2026)

- `MapsProvider` also does `autocomplete`, `place`, `reverse` (Google Places API (New) + Geocoding; mock has 16 Braj places). Public `GET /v1/places/autocomplete|details/:placeId|reverse`. Cab quotes carry `polyline` and `pickupEtaMin`.
- Ride now: cab `pickupAt` may be the current minute (only past times are refused). On accept the order gets a 4-digit `details.cab.rideOtp`; the passenger sees it, the vendor side never does (`forVendor`). Start needs `{otp}` (partner app and vendor portal ask for it).
- App: `CabScreen` = full-screen map + "Where to?" → `ride/place_search_screen.dart` (live search, set on map, temples, popular places) → vehicle list (ETA, drop time, fare, ride now / schedule). `placeOrder` opens `/book/ride/:id` (`ride/ride_screen.dart`, polls every 5 s: finding driver → driver + OTP + call → on trip → done; cancel, SOS).
- Map: `google_maps_flutter` (`ride/ride_map.dart`); needs CI secret `MAPS_API_KEY` (manifest placeholder + `--dart-define=GOOGLE_MAPS=true`), otherwise a route sketch is drawn.

## Navigation and My Trips (11 Dec 2026)

- The shell has three branches only: Home (`/`), Guide (`/guide`), Profile (`/profile`). Every other screen
  (`/temples[/:id]`, `/book/*`, `/guide/planner`, `/guide/call`, `/profile/contacts`, …) is a top-level route
  opened with `push`, so it shows on top of full-screen pages such as My Trips. Pushing a shell-branch
  route from a top-level page left a blank page. `test/core/router_test.dart` guards this.
- The Book hub screen is gone; `/book` redirects to Home.
- My Trips and Aarti use cream backgrounds, Cormorant headings and generated art in `assets/images/trips/`
  and `assets/images/aarti/`.

## Sankalp Seva (17 Dec 2026)

- Read ADR-0022. Experience kind `sankalp` (pandit/experience vendors); 12 categories in `inventory/sankalp-catalogue.ts` (`GET /v1/sankalp/categories`, public `GET /v1/sankalp/mantras?vendorId&category`). Vendors manage `sankalp_mantras` (category, name, text, meaning, jaap count, pandit, active) at `/v1/vendors/:vid/sankalp-mantras`.
- A sankalp booking needs `experience.sankalpCategory`; the active mantra is snapshotted into `details.experience.sankalp`. Seed: two sankalp services + 11 mantras for the demo pandits.
- App `/sankalp` (`features/sankalp`): category grid, mantra card, name / gotra / wish (in `notes`), date + time, seva fee → `placeOrder`. Home: the third glance card is Sankalp (replaced My Trip, next to Aarti, above Live Aarti); Quick access shows Jaap · Sankalp · Chadhava (spa icon) · Panchang · Temples. Pandit Ji list hides sankalp services.
- Partner app: More → Sankalp mantras (`pandit/sankalp_mantras_screen.dart`: stats, All/Active/Archived, search, add/edit sheet, delete); `sankalp` kind + template in Pandit services; order cards show the sankalp and mantra.
- Giriraj Ji Abhishek Seva: experience kind `abhishek` (migration `abhishek_seva`), seeded for pandit-radheshyam at ₹16,000 pilgrim price (Danghati Mandir, 2 families per slot). App `/abhishek` (`sankalp/presentation/abhishek_screen.dart`: hero, price, what's included, package card, Book now → date/time + name/gotra sheet → `placeOrder`, mode at_temple), opened from a card at the top of `/sankalp`. Partner app: `abhishek` kind + template.

## Guide photos and reels editor (21 Dec 2026)

- `GET /v1/ai/guide/places?q=` (public) returns the best local-guide temple match (`GuidePlaceResponse`, with `wikiTitle` from `ai/data/temple-wiki.ts`). The app attaches it to guide answers as `IndiaPlaceCard` (`guide_cards.dart`): photos and map coordinates come from the Wikipedia REST API on the phone (credit line shown), plus reach/best-time highlights, View on Map and Plan Your Trip.
- Reel video editor is Instagram-style: full-bleed 9:16 preview, right tool rail (Text, Filters, Trim, Speed, Sound), swipe on the video to change the filter, Done pill top right.

## AI Pandit Ji (21 Dec 2026)

- ElevenLabs agent "TirthNow AI Pandit Ji" (puja vidhi, path, jyotish/kundli, palmistry, which TirthNow seva fits; never invents prices or muhurat times; Hindi voice Aman, language detection). API: `ELEVENLABS_PANDIT_AGENT_ID`; `POST /v1/ai/voice/agent-session` takes `{agent: 'guide'|'pandit'}`; `voice/config` → `panditAgent`.
- App: `/pandit-ai` = `GuideCallScreen(pandit: true)`. Home header pill (top right) is now "AI Pandit Ji" (the AI Voice pill is gone; Tirth AI stays in the bar). Quick access: Jaap · AI Pandit Ji · Sankalp · Chadhava · Panchang; Temples moved under More.
- Website: the Talk section (#talk) has Tirth Guide | AI Pandit Ji tabs; the widget swaps agent (`NEXT_PUBLIC_ELEVENLABS_PANDIT_AGENT_ID`).
- Guide speed (23 Dec 2026): chat answers use `effort: 'minimal'` (Gemini Flash; Pro gets `low`) and `maxTokens` 1500; the knowledge search has a 1.5 s deadline (offline guide sources only after that); a Gemini model with no response in 20 s is skipped for the next one. App voice: each spoken sentence picks its voice from its script (`_langOf`: Devanagari → hi, Latin → en, other Indic scripts), markdown/links/emoji are stripped (`_speakable`), phone TTS rate 0.42, and a voice question asks for the answer in the chosen voice language (`replyLang`).
- Guide on ElevenLabs only (23 Dec 2026): `LLM_PROVIDER=elevenlabs` + `ELEVENLABS_TEXT_AGENT_ID` (`core/providers/llm/elevenlabs.adapter.ts`: signed URL → WebSocket, text-only, system prompt as override, history folded into the prompt, no tool calls). Removes the separate Gemini bill; voice stays ElevenLabs TTS. Timing questions (aarti/darshan/open/close, en + hi words) get a TEMPLE TIMINGS block in the system prompt (`ChatService.templeTimings`: temples matched by en/hi name words, today or tomorrow's aarti from the calendar + `CatalogFacade.templeHours`), so the guide answers times without tool calls.
- Pandit Ji list hides `sankalp` and `abhishek` services: `GET /v1/experiences?group=pandit` leaves them out (`SEVA_KINDS`) and the Sankalp Seva screen reads `group=seva`.

## Website CMS: careers and blog (1 Jan 2027)

- `cms` module owns `job_openings` and `blog_posts` (status draft | published | archived; `publishedAt` stamped on first publish). Public `GET /v1/cms/jobs[/:slug]`, `GET /v1/cms/posts[/:slug]?tag&q` (published only); admin CRUD at `/v1/admin/cms/jobs|posts` (audited). HTML is cleaned server-side by `cms/services/sanitize.ts` (`sanitize-html` pinned 2.13.1: later versions are ESM and break Jest); `readMinutes` is computed.
- Admin panel: Website blog (`/blog`) and Careers (`/careers`) with the TipTap editor `components/RichEditor.tsx` (headings, lists, quote, code, link, image URL, YouTube, align, highlight), SEO preview, draft / publish / close.
- Website: `/careers/` (expandable job cards, team filter, Apply = email or link) and `/blog/` + `/blog/post/?slug=` (static pages that fetch `NEXT_PUBLIC_API_BASE_URL` client-side, `lib/cms.ts`). The API's `CORS_ORIGINS` must include the website origin.

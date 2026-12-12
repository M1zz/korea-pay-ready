# Korea Pay Ready

## Mission
Help foreign visitors to Korea know, before they pay, whether their card or wallet will work, and what a fair price is.
We do NOT build a payment method or wallet. We build the information and trust layer on top of existing payments.

One-line vision: "Every time you spend money in Korea, you already know it will work."

## Product: four features, one data loop
1. **Prepare** (tab): pre-arrival personalized checklist. Inputs: nationality, card brand(s), phone OS. Output: cards for Transit, KTX/Bus, Delivery, Taxi, Tax refund, Cash/ATM. Each card shows `lastVerified`.
2. **Map** (tab, "Card OK Map"): crowdsourced map of which payment methods each merchant accepts (foreign card, Apple Pay, Alipay+, cash only). One-tap "Worked / Didn't work" report after paying.
3. **Taxi** (tab, "Fair Fare"): estimated fare range (min–max) from origin/destination, Live Activity during the ride, actual-fare logging, English complaint text + link to Seoul's official report channel.
4. **Merchant Kit**: (a) static web generator for multilingual payment stickers with a QR code, (b) App Clip opened by that QR showing the store's accepted payments in the visitor's language plus the one-tap report.

Loop: Prepare acquires users → Map/App Clip collect reports → Fair Fare collects real fares → data improves Prepare and Map → better product acquires more users.
The moat is the payment-acceptance dataset, not the code.

## Non-negotiables
- No account, no login, no Korean phone number. Ever.
- Offline first: the map and guides must work in the subway with no signal (SwiftData cache).
- Location is requested only when a feature needs it (Map open, ride start). No background tracking outside an active ride.
- Reports are anonymous. Store a random install ID, never personal data.
- Policy data (fares, transit rules, guide content) lives in JSON fetched remotely, never hardcoded. Every item carries `lastVerified` (ISO date) and `sourceURL`.
- English is the base language and the fallback; zh-Hans, ja and ko are translated. All user-facing strings go through the String Catalog.
- Accessibility: Dynamic Type, VoiceOver labels on every map marker and control, no color-only status (use icon + text).

## Tech stack
- iOS: Swift 6 (strict concurrency), SwiftUI, iOS 17+, MapKit for SwiftUI, SwiftData, ActivityKit, App Clip target.
- Reports: CloudKit public database (ADR 0003). Planned later for web/App Clip writes: Cloudflare Workers + D1 (TypeScript).
- Merchant web: Cloudflare Pages, static site, PDF generated in the browser.
- Tests: Swift Testing for logic, XCUITest for flows. Workers: Vitest.

## Repository layout
```
ios/
  KoreaPayReady.xcodeproj   # folder-synchronized groups: never edit pbxproj to add files
  KoreaPayReady/            # main app
    App/                    # @main, RootView (TabView)
    Core/                   # Models, Trust, Prepare, Fare, Stores (pure logic + local stores)
    Features/Prepare/
    Features/Map/
    Features/Taxi/
    Resources/              # Localizable.xcstrings, guide.json, fare-rules.json, Assets
  KoreaPayReadyTests/       # Swift Testing
  KoreaPayReadyUITests/     # XCUITest
  KoreaPayReadyClip/        # App Clip target (placeholder screen; content in Phase 3)
  KoreaPayReadyWidgets/     # widget extension with the ride Live Activity (started in Phase 4)
  Shared/                   # compiled into app + widget extension (ActivityAttributes)
backend/                    # Cloudflare Worker + D1 migrations (Phase 2)
web/merchant-kit/           # sticker generator (Phase 3)
content/                    # future source of truth for guide.json and fare-rules.json
docs/decisions/             # ADRs
```

## Current state (v0.1.0 skeleton)
- Done: all five targets (app, App Clip, widgets, unit tests, UI tests) with a shared scheme, tabs, onboarding (nationality + card brands; OS is set to iOS automatically), checklist from bundled guide.json, Card OK map on Apple Maps' real stores (ADR 0004) with reports shared through CloudKit, TrustScorer, ReportPolicy, ChecklistEngine, domain Codable round-trip tests. Guide content researched with sources (items backed only by blogs keep `lastVerified: null`). Fair Fare: `fare-rules.json` (Seoul, official table), `FareEngine` with tests, Taxi tab with route search, fair range, ride with Live Activity, actual fare log, overcharge report help.
- Also done: zh-Hans, ja and ko for all screens and guide.json; taxi departure-time picker, out-of-Seoul detected from the destination, fare range in the home currency (ECB rates via Frankfurter, cached for offline).
- Next: Phase 1 (see docs or the product doc): remote guide updates, SwiftData for check state.

## Domain model (keep names consistent across iOS, backend, web)
- `PaymentMethod`: `foreignCard`, `applePay`, `alipayPlus`, `wechatPay`, `cashOnly`, `koreanCardOnly`
- `Merchant`: id (`PlaceID`: `poi:<lat>,<lng>` of the Apple Maps place, ADR 0004), name? (from Apple Maps, in the visitor's language), lat, lng, source (`seed` | `user` | `merchantVerified`)
- `PaymentReport`: id, merchantId, method, outcome (`worked` | `failed`), cardBrand?, createdAt, installId
- `AcceptanceStatus` per merchant+method, computed from reports in the last 30 days:
  - fewer than 3 reports → `unverified`
  - success rate ≥ 0.8 → `works`; ≤ 0.3 → `fails`; otherwise `mixed`
  - `merchantVerified` source shows a badge but user reports still override after 3+ failures
- Rate limit: one report per installId per merchant per day.
- `FareRule` (from fare-rules.json): region, baseFare, baseDistanceMeters, distanceUnitMeters, distanceUnitFare, timeUnitSeconds, timeUnitFare, slowSpeedThresholdKmh, nightSurcharges[], outOfCitySurcharge, effectiveFrom, sourceURL, lastVerified
- `FareEstimate`: min, max, assumptions[]
- `RideLog`: id, origin, destination, estimate, actualFare?, startedAt, endedAt

## Working rules for Claude Code
- Read `docs/decisions/` before changing architecture. Write a short ADR for any new architectural decision.
- Small, reviewable steps. Each task ends with: build passes, tests pass, a one-paragraph summary of what changed.
- Pure logic (trust scoring, fare engine, checklist rules) goes in `Core/` with unit tests written first.
- Never invent policy facts (fares, which station accepts what). Put a `TODO(verify)` with the field and leave the value in JSON for a human to fill.
- Ask before adding a third-party dependency. Prefer Apple frameworks.
- Code, comments, and commit messages in English.

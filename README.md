# Korea Pay Ready

Know before you pay in Korea. An information and trust layer for foreign visitors: pre-arrival checklist, crowdsourced "Card OK" map, fair taxi fares, and a merchant sticker kit.

## Open and run
1. Open `ios/KoreaPayReady.xcodeproj` (Xcode 16 or later).
2. Signing is automatic (team `QGAQ3AY3R3`, bundle ID `com.ysoup.KoreaPayReady`).
3. Run the `KoreaPayReady` scheme on an iOS 17+ device or simulator. ⌘U runs unit tests and UI tests.

## Targets
| Target | What it is |
| --- | --- |
| `KoreaPayReady` | The app (Prepare, Map, Taxi tabs). Embeds the App Clip and the widget extension. |
| `KoreaPayReadyClip` | App Clip opened from a Merchant Kit sticker QR. Placeholder until Phase 3. |
| `KoreaPayReadyWidgets` | Widget extension with the taxi ride Live Activity. Drawn now, started in Phase 4. |
| `KoreaPayReadyTests` | Swift Testing unit tests for `Core/`. |
| `KoreaPayReadyUITests` | XCUITest flows. |

`ios/Shared/` is compiled into both the app and the widget extension (Live Activity attributes).

## What is in this skeleton (v0.1.0)
- Three tabs: **Prepare**, **Map**, **Taxi**. English is the base language; `zh-Hans`, `ja` and `ko` are fully translated (screens and guide).
- **Prepare**: 2-question onboarding (nationality, card brands), checklist filtered by `ChecklistEngine`, check state saved locally, "Last verified" label on every item. Content in `Resources/guide.json` (all `TODO(verify)` for now).
- **Map**: MapKit map with 3 clearly labeled sample stores, payment method filter, status markers (icon + color), store sheet with one-tap reports. Reports live in memory. A Debug-only button adds sample reports.
- **Taxi** (Fair Fare): pick start and destination (search or tap the map), MapKit route on the map, fair fare range from `Resources/fare-rules.json` (Seoul official table) via `FareEngine`. Start a ride to run a live meter estimate (`FareMeter`: distance when moving, time below 15.72 km/h, surcharge per moment) on screen and in the Live Activity; enter the actual fare after; 20%+ over the range shows an English complaint text and Seoul's report channel.
- **Core**: `TrustScorer` (30-day window, min 3 reports, 0.8 / 0.3 thresholds), `ReportPolicy` (one report per install per store per Korean day), `ChecklistEngine`.
- **Tests** (Swift Testing): trust scoring, report policy, checklist filtering, guide decoding, language fallback.

## Project notes
- The Xcode project uses folder-synchronized groups. Add files by creating them under `ios/KoreaPayReady/` or `ios/KoreaPayReadyTests/`; no need to edit `project.pbxproj`.
- No accounts, no Korean phone number, no tracking. See `CLAUDE.md`.

## Not yet included
App Clip content (Phase 3), starting the Live Activity from a ride (Phase 4), backend (`backend/`), merchant web kit (`web/merchant-kit/`), SwiftData persistence, remote guide updates.

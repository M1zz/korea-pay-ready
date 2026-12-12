# 0003. Payment reports on the CloudKit public database

Date: 2026-12-12
Status: Accepted. Replaces the shared-data part of 0001 for v0.1.

## Context
Reports were held in memory only, so they vanished when the app closed and no visitor
could see another's report. The Card OK map has no value without shared reports.
The Worker + D1 backend from 0001 is not built yet and would add a server to run.

## Decision
- Store each `PaymentReport` as a record in the public database of
  `iCloud.com.ysoup.KoreaPayReady` (record type `PaymentReport`, record name = report id).
  Schema: `ios/CloudKit/schema.ckdb` (`createdAt` queryable).
- Anyone reads without signing in; writing needs an iCloud account. The app never sees
  the Apple Account; records carry only report fields and the random install ID.
- `ReportStore` caches all reports from the last 30 days on disk for offline use and keeps a
  queue of reports not yet uploaded, retried on app activation, on opening the map and
  after each report. Upload is idempotent (same record name).
- `ReportCloud` protocol keeps the store testable and lets a different backend replace CloudKit.

## Consequences
- No server code to run or pay for now.
- Rate limiting (one report per install per store per day) is enforced only on the device.
  A determined abuser could bypass it; revisit with a server if abuse appears.
- Web, Android and the App Clip cannot write without extra work (CloudKit JS or a server).
  When the merchant kit and App Clip need writes, reconsider the Worker from 0001.
- The production schema must be deployed from CloudKit Console before release.

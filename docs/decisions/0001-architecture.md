# 0001. Architecture: iOS app + Cloudflare Workers/D1

Date: 2026-12-10
Status: Accepted

## Context
The map depends on reports shared between visitors, so some shared storage is required. The App Clip, a merchant web page, and a future Android/web client must all read and write the same data. The team is one developer.

## Decision
- iOS app in SwiftUI (iOS 17+, Swift 6). Pure logic in `Core/` with unit tests.
- Shared data on Cloudflare Workers + D1 behind one small API.
- Policy content (guide, fare rules) as versioned JSON, bundled and remotely updatable.

## Alternatives considered
- **CloudKit public database**: zero server code, but writing needs an iCloud sign-in, App Clip write support must be verified, and it blocks web/Android clients.
- **Full backend (e.g. Firebase)**: more features than needed and vendor SDK weight in the App Clip.

## Consequences
- Small TypeScript codebase to maintain in `backend/`.
- Trust scoring logic exists twice (Swift and TypeScript) and must share test cases.

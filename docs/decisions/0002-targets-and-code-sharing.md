# 0002. Targets and code sharing

Date: 2026-12-11
Status: Accepted

## Context
P0 asks for five targets: app, App Clip, Live Activity widget extension, unit tests, UI tests. The app and the widget extension must agree on the Live Activity's `ActivityAttributes`. The App Clip will later need `Core/` logic (trust scoring, models).

## Decision
- All targets use folder-synchronized groups, so new files never touch `project.pbxproj`.
- Team, version, Swift version and deployment target are set once at the project level, so the app, App Clip and extension always share one version.
- `ios/Shared/` is a folder compiled into both the app and the widget extension. It holds only what both sides must agree on.
- The App Clip has no shared code yet. In Phase 3, `Core/` moves into a local Swift package used by the app and the Clip, as planned in the product doc.

## Consequences
- `Info.plist` files of the Clip and widget extension are excluded from target membership in the project file (required for synchronized folders).
- Moving `Core/` into a package later means making its types `public`.

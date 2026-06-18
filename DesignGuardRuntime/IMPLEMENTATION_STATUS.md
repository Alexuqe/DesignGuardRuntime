# Implementation Status

## Completed

- Created monorepo scaffold.
- Implemented `DesignGuardKit` Swift Package source files.
- Implemented runtime snapshot models.
- Implemented SwiftUI `.dgAgentContext(...)` metadata capture via
  `DGSwiftUIMetadataRegistry` (frame + id/component/tokens/source), replacing the
  earlier background "sidecar view" approach.
- Implemented UIKit metadata association (`dgSetContext`).
- Implemented the UIKit view-hierarchy scanner and the snapshot builder that
  merges SwiftUI metadata with the matched UIKit view (frame IoU).
- Implemented best-effort runtime visual extraction (background via
  `backgroundColor` → layer → shape sublayers; guarded corner radius).
- Implemented a pass-through overlay window so the `DG / Scan` button cannot
  block the host app.
- Implemented the bridge HTTP client.
- Implemented the TypeScript Agent Bridge with typed Node APIs, loopback binding,
  body-size limit, payload validation, and atomic latest-snapshot storage.
- Implemented component contract comparison, accessibility audit, and the
  markdown report generator.
- Added example contracts and design tokens.
- Added the demo SwiftUI app (UIKit-backed and pure-SwiftUI button variants),
  `Info.plist`, and an XcodeGen `project.yml`.
- Committed a ready-to-open `DemoApp.xcodeproj` (target `DemoApp`, local Swift
  package `../DesignGuardKit` wired in) so the app opens and runs in Xcode without
  installing XcodeGen. `project.yml` is kept as a regeneration fallback.
- Aligned the DemoApp primary button with the task snippet: `DSButton(title:) {}`
  with the intentional mismatches preserved (height 48 vs contract 52; background
  #6C3DF4 vs `color.primary` #7048E8). The button stays UIKit-backed so the wrong
  color is read back at runtime.
- Fixed overlay attach timing: `DGOverlayController` now defers attachment until a
  `UIWindowScene` activates (`UIScene.didActivateNotification`) when no foreground
  scene exists yet. This is the case when `DesignGuard.start()` runs from
  `App.init()`, where previously the `DG / Scan` overlay silently never appeared.
- Added a CI workflow (bridge + Swift core on Linux, iOS build on macOS).

## Verified

- `bridge`: reproducible install (`npm ci`), TypeScript build, and the extended
  test suite (`npm test`) — contract comparison, the corner-radius null guard,
  the accessibility audit, and a storage round-trip.
- `bridge`: live end-to-end HTTP flow — `POST /api/snapshots` → `GET
  /api/snapshots/latest` → `GET /api/reports/latest` produces the expected two
  issues (height 48 vs 52, background `#6C3DF4` vs `#7048E8`), plus `400`/`413`
  handling.
- `bridge`: re-verified on Windows (Node v24, npm 11) — `npm ci`, `npm test`
  ("DesignGuard bridge tests passed"), and the live flow above with a snapshot of
  the exact shape the SDK uploads (`settings.save_button`). Report shows the
  height and `backgroundColor` mismatches with `Source: SettingsView.swift:26`.

## Not yet verified in this environment

The environment for the latest change is **Windows** (no macOS, Xcode, or iOS
Simulator). The following were written/edited and reviewed but **not compiled or
run** here — they must be validated on a Mac:

- `DesignGuardKit` compilation against UIKit/SwiftUI (the `#if canImport(UIKit)`
  code paths), including the overlay attach-timing fix. Validate with the
  `ios-build` CI job or Xcode on macOS.
- `DemoApp.xcodeproj` opening/building. The project file was hand-authored from
  `project.yml` and could not be opened on Windows. If Xcode rejects it,
  regenerate with `cd ios/DemoApp && xcodegen generate` (the `project.yml`
  fallback) and report the error.
- Runtime behavior on a Simulator: overlay appearance (`DG / Scan`), tap-to-scan,
  the SwiftUI metadata → UIKit view merge, and on-device color/radius extraction.

## Verification matrix

| Layer | How it is verified | Runs on Windows? |
|---|---|---|
| Bridge (`npm test`, live HTTP flow) | This session + CI `bridge` job | ✅ yes |
| SDK core (models, geometry, JSON) | CI `sdk-core` (`swift test`, Linux) | ❌ no |
| SDK iOS (UIKit/SwiftUI compile) | CI `ios-build` (`xcodebuild`, macOS) | ❌ no |
| DemoApp build + Simulator run | Manual on Mac (runbook below) | ❌ no |

## Next recommended steps

1. On macOS: `open ios/DemoApp/DemoApp.xcodeproj` (no XcodeGen needed), run on a
   Simulator with the bridge running, tap `DG / Scan`, and confirm
   `/api/snapshots/latest` and `/api/reports/latest`. If the project will not
   open, fall back to `xcodegen generate`.
2. If the SwiftUI button does not match a rendered view (no `backgroundColor` in
   the snapshot), tune the coordinate conversion and the `minimumOverlap`
   threshold in `DGRuntimeSnapshotBuilder`.

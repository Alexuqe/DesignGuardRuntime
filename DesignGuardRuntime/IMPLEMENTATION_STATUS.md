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
- Added a CI workflow (bridge + Swift core on Linux, iOS build on macOS).

## Verified

- `bridge`: reproducible install (`npm ci`), TypeScript build, and the extended
  test suite (`npm test`) — contract comparison, the corner-radius null guard,
  the accessibility audit, and a storage round-trip.
- `bridge`: live end-to-end HTTP flow — `POST /api/snapshots` → `GET
  /api/snapshots/latest` → `GET /api/reports/latest` produces the expected two
  issues (height 48 vs 52, background `#6C3DF4` vs `#7048E8`), plus `400`/`413`
  handling.

## Not yet verified in this environment

The CI/dev container used for the last change is Linux-only (no macOS, Xcode, or
iOS Simulator), so the following were written and reviewed but **not compiled or
run** here:

- `DesignGuardKit` compilation against UIKit/SwiftUI (the `#if canImport(UIKit)`
  code paths). Validate with the `ios-build` CI job or Xcode on macOS.
- Runtime behavior on a Simulator: overlay appearance, tap-to-scan, the SwiftUI
  metadata → UIKit view merge, and on-device color/radius extraction.
- The DemoApp project (generated from `project.yml` via XcodeGen, or assembled
  manually per `ios/DemoApp/README.md`).

## Next recommended steps

1. On macOS: `cd ios/DemoApp && xcodegen generate && open DemoApp.xcodeproj`,
   run on a Simulator with the bridge running, tap `DG / Scan`, and confirm
   `/api/snapshots/latest` and `/api/reports/latest`.
2. If the SwiftUI button does not match a rendered view, tune the coordinate
   conversion and the `minimumOverlap` threshold in `DGRuntimeSnapshotBuilder`.

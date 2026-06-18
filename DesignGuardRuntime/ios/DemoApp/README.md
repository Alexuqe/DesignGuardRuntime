# DesignGuard DemoApp

A minimal SwiftUI app that integrates `DesignGuardKit`, shows the `DG / Scan`
overlay, and produces a runtime snapshot with intentional design-contract
violations so the bridge report has something to find.

> A ready-to-open `DemoApp.xcodeproj` is committed (Option A). If Xcode ever
> rejects it, regenerate it from `project.yml` with XcodeGen (Option B). The two
> stay in sync — `project.yml` is the source of truth for the build settings.

## Option A — Open the committed project (recommended)

```bash
cd ios/DemoApp
open DemoApp.xcodeproj        # local package ../DesignGuardKit is already wired in
```

## Option B — Regenerate with XcodeGen (fallback)

```bash
brew install xcodegen        # one-time
cd ios/DemoApp
xcodegen generate            # reads project.yml -> DemoApp.xcodeproj
open DemoApp.xcodeproj
```

The spec in `project.yml` already wires the local Swift package
(`../DesignGuardKit`), the `Info.plist`, and the `DEBUG` compilation condition.

## Option C — Create the project manually in Xcode

1. Xcode → File → New → Project → iOS → App.
   - Product Name: `DemoApp`
   - Interface: SwiftUI, Language: Swift
   - Bundle Identifier: `com.designguard.demo`
2. Delete Xcode's generated `ContentView.swift` and the auto-created
   `DemoApp.swift`. Add the files already in `DemoApp/` instead:
   - `DemoApp.swift`, `DesignGuardBootstrap.swift`
   - `Views/SettingsView.swift`
   - `Components/DSButton.swift`, `Components/DSButtonSwiftUI.swift`
3. Use the provided `DemoApp/Info.plist` (Target → Build Settings →
   `INFOPLIST_FILE = DemoApp/Info.plist`, `GENERATE_INFOPLIST_FILE = NO`).
4. File → Add Package Dependencies → Add Local… → select `ios/DesignGuardKit`,
   then add the `DesignGuardKit` product to the `DemoApp` target.

## Run the end-to-end scenario

```bash
# 1. Start the bridge (separate terminal)
cd ../../bridge
npm start                    # http://127.0.0.1:4545

# 2. Run DemoApp on an iOS Simulator from Xcode (⌘R)
# 3. Tap the floating "DG" button (bottom-right), then "Scan"
# 4. Read back what the SDK captured:
curl http://127.0.0.1:4545/api/snapshots/latest
curl http://127.0.0.1:4545/api/reports/latest
```

Expected report: two issues on `settings.save_button` — `height mismatch`
(48 vs 52) and `backgroundColor mismatch` (#6C3DF4 vs #7048E8).

## Notes

- The SDK only starts under `#if DEBUG` (see `DesignGuardBootstrap.swift`), so a
  Release build ships without DesignGuard.
- `NSAllowsLocalNetworking` in `Info.plist` lets the app reach the cleartext
  local bridge; this is a debug/QA convenience, not for production.
- `settings.save_button` is UIKit-backed on purpose so its real color/size are
  readable. `settings.save_button_swiftui` is pure SwiftUI and demonstrates that
  SwiftUI visual properties often scan as `null`.

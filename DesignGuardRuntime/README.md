# DesignGuard Runtime

MVP scaffold for an iOS runtime UI context layer for QA and AI agents.

## Contains

- `ios/DesignGuardKit` — Swift Package for runtime UI scanning.
- `ios/DemoApp` — SwiftUI demo files showing SDK usage.
- `bridge` — TypeScript local Agent Bridge.
- `contracts` — JSON examples for design tokens, component contracts, and snapshots.
- `docs` — architecture and roadmap notes.

## MVP goal

1. Run an iOS app with `DesignGuardKit`.
2. Scan the current screen.
3. Export runtime UI data as JSON.
4. Send the snapshot to a local bridge.
5. Let an AI agent consume this context via tool/resource-style APIs.

## Bridge verification

```bash
cd bridge
npm test
```

## SDK usage

```swift
#if DEBUG
import DesignGuardKit

DesignGuard.start(
    configuration: .init(
        projectId: "demo-ios",
        environment: .debug,
        bridgeURL: URL(string: "http://localhost:4545")
    )
)
#endif
```

## SwiftUI metadata

```swift
DSButton(title: "Save") {}
    .dgAgentContext(
        id: "settings.save_button",
        component: "Button/Primary/Large",
        tokens: [
            .color("color.primary"),
            .font("font.button"),
            .radius("radius.m")
        ]
    )
```

## Current limitation

The Swift package includes UIKit/SwiftUI conditional code and should be compiled in Xcode/macOS/iOS environment for full runtime validation.

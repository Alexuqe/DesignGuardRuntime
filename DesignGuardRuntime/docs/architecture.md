# Architecture

```text
iOS App
  ↓
DesignGuardKit
  ↓
Runtime UI Snapshot
  ↓
Local HTTP bridge
  ↓
DesignGuard Agent Bridge
  ↓
Agent tools/resources/prompts
  ↓
AI Agent
```

## Modules

| Module | Responsibility |
|---|---|
| DesignGuardKit | Runtime scanning, SwiftUI/UIKit metadata, overlay, snapshot export. |
| Agent Bridge | Receives snapshots, stores latest state, compares contracts, generates reports. |
| Contracts | Design tokens and component rules. |
| DemoApp | Integration sample with intentional UI mistakes. |

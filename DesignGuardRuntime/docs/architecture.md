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

## How metadata reaches the snapshot

A view can be annotated two ways, and they converge in the snapshot builder:

- **UIKit**: `view.dgSetContext(id:component:tokens:)` stores `DGViewMetadata`
  as an associated object directly on the view.
- **SwiftUI**: `.dgAgentContext(id:component:tokens:)` cannot hang data on the
  rendered `UIView` (SwiftUI does not expose it), so it publishes the metadata
  plus the view's window-space frame into `DGSwiftUIMetadataRegistry`.

At scan time `DGRuntimeSnapshotBuilder`:

1. Emits an element for every UIKit view that carries `DGViewMetadata`.
2. For each SwiftUI registry entry, finds the rendered view whose frame best
   overlaps the registered frame (intersection-over-union, see `DGGeometry`) and
   **merges** the semantic metadata with that view's runtime visuals (type,
   text, font, colors, corner radius).

Visual extraction is best-effort: SwiftUI frequently paints into a layer or a
shape sublayer rather than `UIView.backgroundColor`, and `.clipShape` does not
set `layer.cornerRadius`. The SDK probes those, and the bridge only compares a
property when the runtime actually measured a value, so unreadable SwiftUI
properties do not produce false mismatches.

## Bridge hardening

- Binds to `127.0.0.1` by default (override with `HOST`) so snapshots are not
  exposed to the local network.
- Enforces a request body-size limit (`413`) and validates snapshot payloads
  (`400`).
- Writes `latest.json` atomically (temp file + rename) and prunes snapshot
  history.

## Testability

`DGGeometry` (frame matching) is pure Foundation, so it is unit-tested on any
platform without an iOS Simulator. CI runs the bridge tests and the Swift core
tests on Linux, and compiles the UIKit/SwiftUI code on macOS.

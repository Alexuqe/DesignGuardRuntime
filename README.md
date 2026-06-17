# DesignGuard Runtime

**DesignGuard Runtime** is an iOS SDK + Local Agent Bridge for inspecting the real runtime UI state of an application.

The core idea: a developer, QA engineer, or AI agent should not rely only on screenshots. They should receive structured runtime UI data: `frame`, `text`, `font`, `colors`, `cornerRadius`, `accessibility`, `component`, `tokens`, and `source file/line`.

```text
iOS App
  ↓
DesignGuardKit SDK
  ↓
Scan current screen
  ↓
Runtime Snapshot JSON
  ↓
Local Agent Bridge
  ↓
Contracts / Tokens / Reports
  ↓
QA / Developer / AI Agent
```

---

## 1. MVP Scope

| Area | Status |
|---|---:|
| `ios/DesignGuardKit` Swift Package | available |
| `DesignGuard.start(...)` | available |
| SwiftUI `.dgAgentContext(...)` | available |
| UIKit `UIView.dgSetContext(...)` | available |
| Runtime models | available |
| UIKit view hierarchy scanner | available |
| Overlay `DG / Scan` | available |
| Local TypeScript bridge | available |
| `POST /api/snapshots` | available |
| `GET /api/snapshots/latest` | available |
| `GET /api/reports/latest` | available |
| `GET /api/tools` | available |
| Component contracts | available |
| Design tokens | available |
| Accessibility audit | available |
| Markdown QA report | available |
| Full Figma integration | not included yet |
| Full SaaS dashboard | not included yet |
| Xcode Extension | not included yet |
| Automatic code fixing | not included yet |

---

## 2. Repository Structure

```text
DesignGuardRuntime/
├── README.md
├── IMPLEMENTATION_STATUS.md
├── docs/
│   ├── architecture.md
│   ├── mvp-scope.md
│   └── roadmap.md
├── contracts/
│   ├── design-tokens.example.json
│   ├── component-contracts.example.json
│   └── snapshot.schema.json
├── bridge/
│   ├── package.json
│   ├── src/
│   │   ├── server/
│   │   ├── storage/
│   │   ├── tools/
│   │   ├── mcp/
│   │   └── contracts/
│   └── tests/
└── ios/
    ├── DesignGuardKit/
    │   ├── Package.swift
    │   ├── Sources/DesignGuardKit/
    │   └── Tests/
    └── DemoApp/
        └── DemoApp/
```

---

## 3. Requirements

### For iOS developers

| Requirement | Recommended version / condition |
|---|---|
| macOS | recent stable version |
| Xcode | supports Swift Package Manager and iOS Simulator |
| iOS target | iOS 15+ recommended |
| Swift | Swift 5.9+ recommended |
| Node.js | 18+ recommended |
| npm | bundled with Node.js |

### For QA engineers

| Requirement | Why it is needed |
|---|---|
| Mac with the bridge running | receives snapshots from the app |
| iOS Simulator or QA build on a device | opens the target screen |
| Access to bridge endpoints | reads latest snapshot/report |
| DEBUG / STAGING build | SDK must not run in production |

---

## 4. Quick Start

### 4.1. Start the Agent Bridge

From the project root:

```bash
cd bridge
npm install
npm test
npm run start
```

Expected output:

```text
[DesignGuard] Agent Bridge listening on http://localhost:4545
```

Check that the bridge is alive:

```bash
curl http://localhost:4545/health
```

Expected response:

```json
{
  "status": "ok",
  "service": "designguard-agent-bridge"
}
```

---

### 4.2. Add the SDK to an iOS app

In Xcode:

```text
File
  → Add Package Dependencies
  → Add Local...
  → ios/DesignGuardKit
```

Then add `DesignGuardKit` to the app target.

---

### 4.3. Start the SDK from the app

Use your `App`, `AppDelegate`, or a dedicated bootstrap file:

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

Rule:

```text
DesignGuard should run only in DEBUG / STAGING / QA builds.
```

Do not enable the SDK in production without a dedicated feature flag and a security review.

---

# 5. Developer Guide

## 5.1. Developer responsibility

The developer should help the SDK understand the semantic meaning of UI elements.

Without metadata, the SDK can usually see only technical data:

```text
UIButton
frame: 343 x 48
text: Save
```

With metadata, the SDK can see useful product/design context:

```text
id: settings.save_button
component: Button/Primary/Large
token: color.primary
source: SettingsView.swift:42
```

---

## 5.2. Mark SwiftUI elements

Use `.dgAgentContext(...)`.

```swift
DSButton(title: "Save") {
    viewModel.save()
}
.dgAgentContext(
    id: "settings.save_button",
    component: "Button/Primary/Large",
    tokens: [
        .color("color.primary"),
        .font("font.button"),
        .radius("radius.m"),
        .size("size.button.large.height")
    ]
)
```

What this gives you:

| Field | Purpose |
|---|---|
| `id` | stable element identifier |
| `component` | link to a design system component |
| `tokens` | link to design tokens |
| `file` / `line` | source mapping through `#fileID` and `#line` |

---

## 5.3. Mark UIKit elements

Example:

```swift
let button = UIButton(type: .system)
button.setTitle("Save", for: .normal)
button.accessibilityIdentifier = "settings.save_button"

button.dgSetContext(
    id: "settings.save_button",
    component: "Button/Primary/Large",
    tokens: [
        .color("color.primary"),
        .font("font.button"),
        .radius("radius.m")
    ]
)
```

Recommended rule:

```text
Keep accessibilityIdentifier and DesignGuard id identical when possible.
```

This lets QA, UI tests, the runtime scanner, and agents refer to the same element consistently.

---

## 5.4. Naming convention for `id`

Format:

```text
screen.section.element
```

Examples:

| UI element | ID |
|---|---|
| Save button on Settings | `settings.save_button` |
| Logout button on Profile | `profile.logout_button` |
| Email field on Login | `login.email_text_field` |
| Continue button on Onboarding | `onboarding.continue_button` |
| Plan card on Paywall | `paywall.pro_plan_card` |

Bad names:

```text
button1
save
primaryButton
Group482
```

Good names:

```text
settings.save_button
profile.avatar_image
checkout.total_price_label
```

---

## 5.5. Naming convention for `component`

Format:

```text
Component/Variant/Size
```

Examples:

| Component | Component name |
|---|---|
| large primary button | `Button/Primary/Large` |
| medium secondary button | `Button/Secondary/Medium` |
| screen title | `Text/Title/Large` |
| profile card | `Card/Profile/Default` |
| email field | `TextField/Email/Default` |

---

## 5.6. Design tokens

File:

```text
contracts/design-tokens.example.json
```

Example:

```json
{
  "color.primary": "#7048E8",
  "color.text.inverse": "#FFFFFF",
  "font.button": {
    "size": 16,
    "weight": "semibold"
  },
  "radius.m": 12,
  "size.button.large.height": 52
}
```

Rule:

```text
Runtime UI should be compared against tokens and component contracts, not random Figma layers.
```

---

## 5.7. Component contracts

File:

```text
contracts/component-contracts.example.json
```

Example:

```json
{
  "Button/Primary/Large": {
    "height": 52,
    "cornerRadius": 12,
    "backgroundColor": "color.primary",
    "textColor": "color.text.inverse",
    "font": "font.button"
  }
}
```

Meaning:

```text
Any runtime element with component = Button/Primary/Large should satisfy this contract.
```

---

## 5.8. Scan a screen

1. Start the bridge:

```bash
cd bridge
npm run start
```

2. Run the iOS app in Simulator.

3. Open the target screen.

4. Tap the overlay button:

```text
DG / Scan
```

5. Check the latest snapshot:

```bash
curl http://localhost:4545/api/snapshots/latest
```

6. Check the markdown report:

```bash
curl http://localhost:4545/api/reports/latest
```

---

## 5.9. Expected snapshot shape

Example element:

```json
{
  "id": "settings.save_button",
  "component": "Button/Primary/Large",
  "type": "UIButton",
  "text": "Save",
  "frame": {
    "x": 16,
    "y": 640,
    "width": 343,
    "height": 48
  },
  "colors": {
    "background": "#6C3DF4",
    "text": "#FFFFFF"
  },
  "cornerRadius": 12,
  "source": {
    "file": "SettingsView.swift",
    "line": 42
  },
  "tokens": [
    {
      "kind": "color",
      "name": "color.primary"
    }
  ]
}
```

---

## 5.10. Developer checklist before PR

| Check | Required |
|---|---:|
| SDK is enabled only in DEBUG/STAGING | yes |
| Key elements have `.dgAgentContext(...)` | yes |
| `id` is stable and human-readable | yes |
| `component` matches component contracts | yes |
| Interactive elements have `accessibilityIdentifier` | yes |
| Runtime scan is sent to the bridge | yes |
| `/api/reports/latest` returns the expected report | yes |
| High severity issues are fixed | yes |

---

# 6. QA Guide

## 6.1. What QA can verify with DesignGuard

DesignGuard helps verify:

| Check type | Example |
|---|---|
| Layout | button is 48 pt instead of 52 pt |
| Color | `#6C3DF4` instead of `color.primary` |
| Typography | font size 15 instead of 16 |
| Radius | radius 8 instead of 12 |
| Accessibility | missing label / identifier |
| Tap target | button smaller than 44x44 |
| Duplicate identifiers | two elements share the same id |

---

## 6.2. QA flow

```text
1. Start the bridge
2. Run the QA build
3. Open the target screen
4. Tap DG / Scan
5. Open the latest report
6. Review the list of issues
7. Send the report to the developer or an agent
```

---

## 6.3. Open the report

In the terminal:

```bash
curl http://localhost:4545/api/reports/latest
```

If you need the raw JSON snapshot:

```bash
curl http://localhost:4545/api/snapshots/latest
```

If you need the list of available tools:

```bash
curl http://localhost:4545/api/tools
```

---

## 6.4. Read the report

Example:

```md
# UI Review: SettingsView

## Summary

Found 2 issue(s).

## Issues

### 1. height mismatch

- Element: `settings.save_button`
- Component: `Button/Primary/Large`
- Type: `layout`
- Severity: `high`
- Expected: `52`
- Actual: `48`
- Source: `SettingsView.swift:42`
```

Field meaning:

| Field | Meaning |
|---|---|
| `Element` | specific UI element |
| `Component` | design system component |
| `Type` | issue category |
| `Severity` | issue importance |
| `Expected` | value from contract/token |
| `Actual` | value observed at runtime |
| `Source` | file and line for the developer |

---

## 6.5. Severity levels

| Severity | Meaning | Recommended action |
|---|---|---|
| `high` | visible UI or accessibility issue | block release / fix before merge |
| `medium` | design-system violation without critical UX impact | fix in the current sprint |
| `low` | cosmetic issue or warning | create backlog issue if needed |

---

## 6.6. QA bug report template

```md
## UI Issue

Screen:
`SettingsView`

Element:
`settings.save_button`

Component:
`Button/Primary/Large`

Problem:
Button height does not match the design contract.

Expected:
`height = 52`

Actual:
`height = 48`

Severity:
`high`

Source:
`SettingsView.swift:42`

Attachments:
- DesignGuard report
- Screenshot if available

Steps:
1. Open the app
2. Go to Settings
3. Tap DG / Scan
4. Open the latest report
```

---

## 6.7. QA release checklist

| Check | Required |
|---|---:|
| Main screens were scanned | yes |
| No high severity issues remain | yes |
| No high severity accessibility issues remain | yes |
| Report is attached to the task/release if needed | recommended |
| Issues with source file/line were sent to developers | yes |
| Scan was repeated after fixes | yes |

---

# 7. Agent / Skill Guide

## 7.1. Terms

| Term | Meaning in this project |
|---|---|
| **Agent** | AI assistant that analyzes snapshots/reports |
| **Skill** | predefined agent workflow/instruction |
| **Tool** | function an agent can call |
| **Resource** | data an agent can read |
| **Prompt** | reusable instruction for an agent |
| **MCP-like server** | layer exposing tools/resources/prompts |
| **Snapshot** | JSON with runtime UI state |
| **Contract** | expected component rules |
| **Token** | design-system value: color, size, radius, font |

---

## 7.2. Basic agent flow

```text
1. User opens the app
2. User taps DG / Scan
3. SDK sends snapshot to the bridge
4. Agent reads latest snapshot/report
5. Agent compares actual vs expected
6. Agent returns:
   - list of issues
   - severity
   - source file/line
   - suggested fixes
```

---

## 7.3. Available HTTP endpoints

| Endpoint | Method | Purpose |
|---|---:|---|
| `/health` | `GET` | check that the bridge is running |
| `/api/snapshots` | `POST` | SDK uploads a snapshot |
| `/api/snapshots/latest` | `GET` | get the latest runtime snapshot |
| `/api/reports/latest` | `GET` | get the markdown QA report |
| `/api/tools` | `GET` | get available agent tools |

---

## 7.4. Available agent tools in the MVP

The bridge currently declares these tools:

```text
get_latest_snapshot
compare_with_contracts
run_accessibility_audit
generate_qa_report
```

Purpose:

| Tool | What it does |
|---|---|
| `get_latest_snapshot` | returns the latest runtime snapshot |
| `compare_with_contracts` | compares UI with contracts/tokens |
| `run_accessibility_audit` | finds accessibility issues |
| `generate_qa_report` | generates a markdown report |

---

## 7.5. Skill: DesignGuard UI Review Agent

Use this skill when you need to review the current screen.

```text
Role:
You are a senior iOS UI reviewer.

Input:
Use DesignGuard latest runtime snapshot and latest report.

Goal:
Find visual, layout, color, typography, radius, and accessibility issues.

Rules:
- Do not invent missing Figma data.
- Use only data from snapshot/report/contracts/tokens.
- If data is missing, mark confidence as low.
- Do not modify code automatically.
- Suggest fixes only as text.

For every issue include:
- element id
- component name
- issue type
- severity
- expected value
- actual value
- source file and line
- suggested SwiftUI/UIKit fix
```

---

## 7.6. Skill: QA Bug Report Agent

Use this skill when you need to convert a report into a bug report.

```text
Role:
You are a QA engineer preparing a concise bug report.

Input:
Use DesignGuard latest markdown report.

Goal:
Create a bug report that can be pasted into Jira, Linear, or GitHub Issues.

Output format:
- Title
- Environment
- Screen
- Element
- Component
- Steps to reproduce
- Expected result
- Actual result
- Severity
- Source file/line
- Attachments/checks

Rules:
- Keep the report factual.
- Do not add assumptions.
- If screenshot is missing, write "Screenshot not provided".
```

---

## 7.7. Skill: Fix Suggestion Agent

Use this skill when you need a safe code-fix suggestion.

```text
Role:
You are a senior iOS engineer.

Input:
Use DesignGuard latest snapshot/report.

Goal:
Suggest minimal safe SwiftUI/UIKit fixes.

Rules:
- Do not edit files automatically.
- Do not create commits.
- Do not push branches.
- Prefer design-system components over hardcoded values.
- Prefer tokens over raw hex/colors/sizes.
- Explain why the fix is correct.

For every fix include:
- affected element id
- source file/line
- current problem
- recommended fix
- code snippet
- verification step
```

---

## 7.8. Skill: Accessibility Review Agent

Use this skill for accessibility review.

```text
Role:
You are an iOS accessibility reviewer.

Input:
Use DesignGuard snapshot and accessibility audit result.

Goal:
Find accessibility issues and propose fixes.

Check:
- missing accessibilityIdentifier
- missing accessibilityLabel
- too small tap target
- duplicate identifiers
- fixed font size risk
- weak text contrast if color data is available

Output:
- issue
- affected element
- severity
- why it matters
- suggested iOS fix
```

---

## 7.9. Example prompt for an agent

```text
Use DesignGuard.

1. Read the latest runtime snapshot from:
   http://localhost:4545/api/snapshots/latest

2. Read the latest report from:
   http://localhost:4545/api/reports/latest

3. Find all high severity UI and accessibility issues.

4. For each issue, provide:
   - element id
   - component name
   - expected value
   - actual value
   - source file and line
   - suggested SwiftUI/UIKit fix

Rules:
- Do not invent Figma data.
- Do not edit files automatically.
- If confidence is low, say why.
```

---

## 7.10. If an agent cannot access localhost

Some agents cannot directly access `localhost`.

Use file export instead:

```bash
curl http://localhost:4545/api/snapshots/latest > designguard-snapshot.json
curl http://localhost:4545/api/reports/latest > designguard-report.md
```

Then attach or paste these files into the agent:

```text
designguard-snapshot.json
designguard-report.md
```

Prompt:

```text
Analyze these DesignGuard files.
Use the report as the primary source and the snapshot as structured context.
Suggest fixes, but do not modify code automatically.
```

---

## 7.11. Agent permission levels

| Level | Allowed | MVP status |
|---|---|---:|
| `read-only` | read snapshots/reports/contracts | allowed |
| `suggest` | suggest text fixes | allowed |
| `draft` | prepare issue/patch draft | manual only |
| `write` | edit code | not allowed |
| `push` | push changes | not allowed |
| `create external issue` | create issue in external system | not allowed in MVP |

Rule:

```text
In the MVP, agents must not modify code directly.
They should only analyze and suggest changes.
```

---

# 8. MCP-like Scenario

The MVP includes a minimal MCP-like layer in `bridge/src/mcp/minimalMcpServer.ts`.

Target model:

```text
Agent
  ↓
MCP Tool: get_latest_snapshot
  ↓
MCP Tool: compare_with_contracts
  ↓
MCP Tool: run_accessibility_audit
  ↓
MCP Tool: generate_qa_report
  ↓
Human-approved fix suggestion
```

Available resources (declared in `minimalMcpServer.ts`):

```text
designguard://snapshots/latest
designguard://reports/latest
```

Planned resources:

```text
designguard://screens/current
designguard://contracts/components
designguard://contracts/tokens
```

Planned prompts:

```text
review_current_screen
find_design_token_violations
audit_accessibility
prepare_qa_report
suggest_swiftui_fix
```

---

# 9. Troubleshooting

## 9.1. Bridge does not start

Check:

```bash
cd bridge
npm test
npm run start
```

If the port is already in use:

```bash
PORT=4546 npm run start
```

Then update the iOS SDK URL:

```swift
bridgeURL: URL(string: "http://localhost:4546")
```

---

## 9.2. `/api/snapshots/latest` returns `404`

Reason:

```text
The bridge is running, but the app has not uploaded a snapshot yet.
```

Fix:

```text
1. Run the app
2. Open the target screen
3. Tap DG / Scan
4. Repeat the curl request
```

---

## 9.3. Report is empty

Possible reasons:

| Reason | What to check |
|---|---|
| No component metadata | add `.dgAgentContext(...)` |
| Component name mismatch | compare with `component-contracts.example.json` |
| No tokens | add tokens to `.dgAgentContext(...)` |
| Contract does not describe this property | add a rule to the contract |

---

## 9.4. Agent invents data

Fix:

```text
Give the agent this rule:
Use only DesignGuard snapshot/report data.
If data is missing, say "data is missing".
Do not infer values from screenshot.
```

---

## 9.5. SDK accidentally ships to production

Check:

```swift
#if DEBUG
DesignGuard.start(...)
#endif
```

`DGEnvironment` has no `production` value (only `.debug`, `.staging`, `.qa`),
so the compile-time `#if DEBUG` gate above is the guard. Never call
`DesignGuard.start(...)` outside a DEBUG / STAGING / QA build flag.

---

# 10. First End-to-End Scenario

## Goal

Prove that an agent or QA engineer can receive real runtime UI data.

## Steps

1. Start the bridge:

```bash
cd bridge
npm run start
```

2. Run DemoApp in iOS Simulator.

3. Open `SettingsView`.

4. Tap:

```text
DG / Scan
```

5. Check the snapshot:

```bash
curl http://localhost:4545/api/snapshots/latest
```

6. Check the report:

```bash
curl http://localhost:4545/api/reports/latest
```

## Expected result

The report should show issues like:

```text
settings.save_button
height mismatch
Expected: 52
Actual: 48
Source: SettingsView.swift:42
```

---

# 11. What the MVP Must Not Promise

| Do not promise | Reason |
|---|---|
| Full understanding of arbitrary SwiftUI without metadata | SwiftUI does not expose all modifiers through public APIs |
| Automatic understanding of messy Figma files | requires structure, tokens, or mapping |
| Pixel-perfect diff with no false positives | adaptive UI creates many valid visual states |
| Auto-fix without developer approval | unsafe for code and product quality |
| Production monitoring | MVP is for debug/staging/QA only |

> **Note:** `DesignGuardKit` contains UIKit/SwiftUI conditional code and must be
> compiled in an Xcode / macOS / iOS environment for full runtime validation.

---

# 12. Roadmap

| Version | Goal |
|---|---|
| `v0.1` | SDK + snapshot + bridge + report |
| `v0.2` | improved contract comparison |
| `v0.3` | complete agent prompts/tools |
| `v0.4` | Figma tokens/components import |
| `v0.5` | Xcode Extension for `.dgAgentContext(...)` |
| `v0.6` | CI mode |
| `v1.0` | SaaS dashboard for teams |

---

## Core Principle

```text
AI should not look at a screenshot and guess.
AI should receive a structured runtime model of native UI.
```

That means the agent can see:

```text
Button/Primary/Large
source: SettingsView.swift:42
actual height: 48
expected height: 52
actual color: #6C3DF4
expected token: color.primary = #7048E8
```

Based on that, an agent, QA engineer, or developer can quickly understand:

```text
what is broken
where it is broken
why it is wrong
how to fix it
how to verify it after the fix
```

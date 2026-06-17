import assert from "node:assert"
import fs from "node:fs"
import os from "node:os"
import path from "node:path"
import { compareWithContracts } from "../src/tools/compareWithContracts.js"
import { runAccessibilityAudit } from "../src/tools/accessibilityAudit.js"
import { generateMarkdownReport } from "../src/tools/reportGenerator.js"
import { SnapshotStorage } from "../src/storage/snapshotStorage.js"
import type { DGRuntimeSnapshot } from "../src/contracts/types.js"

const snapshot: DGRuntimeSnapshot = {
  sessionId: "test",
  app: { bundleId: "com.demo" },
  device: { name: "iPhone", systemName: "iOS", systemVersion: "18", scale: 3 },
  screen: { name: "SettingsView" },
  createdAt: new Date().toISOString(),
  elements: [
    {
      id: "settings.save_button",
      component: "Button/Primary/Large",
      type: "UIButton",
      text: "Save",
      frame: { x: 16, y: 640, width: 343, height: 48 },
      colors: { background: "#6C3DF4", text: "#FFFFFF" },
      cornerRadius: 12,
      accessibility: { identifier: "settings.save_button", label: "Save", traits: "button", isAccessibilityElement: true },
      source: { file: "SettingsView.swift", line: 42 },
      tokens: [{ kind: "color", name: "color.primary" }]
    }
  ]
}

const contracts = {
  "Button/Primary/Large": {
    height: 52,
    cornerRadius: 12,
    backgroundColor: "color.primary"
  }
}
const tokens = { "color.primary": "#7048E8" }

// 1. Contract comparison finds exactly the height + background color mismatches.
const issues = compareWithContracts(snapshot, contracts, tokens)
assert.equal(issues.length, 2, "expected height + backgroundColor issues")
assert.equal(issues[0].property, "height")
assert.equal(issues[1].property, "backgroundColor")

// 2. An unreadable SwiftUI corner radius (null) must NOT produce a false radius
//    mismatch even when the contract specifies one.
const swiftUiSnapshot: DGRuntimeSnapshot = {
  ...snapshot,
  elements: [
    {
      ...snapshot.elements[0],
      id: "settings.save_button_swiftui",
      frame: { x: 16, y: 700, width: 343, height: 52 },
      colors: null,
      cornerRadius: null
    }
  ]
}
const swiftUiIssues = compareWithContracts(swiftUiSnapshot, contracts, tokens)
assert.equal(swiftUiIssues.length, 0, "null visuals must not create false issues")

// 2b. A measured corner radius of 0 IS compared: a UIKit view that forgets a
//     required radius must be reported, not silently treated as unmeasured.
const zeroRadiusSnapshot: DGRuntimeSnapshot = {
  ...snapshot,
  elements: [
    {
      ...snapshot.elements[0],
      frame: { x: 16, y: 640, width: 343, height: 52 },
      colors: null,
      cornerRadius: 0
    }
  ]
}
const zeroRadiusIssues = compareWithContracts(zeroRadiusSnapshot, contracts, tokens)
assert.equal(zeroRadiusIssues.length, 1, "a measured radius of 0 must be compared")
assert.equal(zeroRadiusIssues[0].property, "cornerRadius")

// 3. Accessibility audit flags a too-small interactive tap target.
const a11ySnapshot: DGRuntimeSnapshot = {
  ...snapshot,
  elements: [
    {
      ...snapshot.elements[0],
      id: null,
      accessibility: null,
      frame: { x: 0, y: 0, width: 20, height: 20 }
    }
  ]
}
const a11yIssues = runAccessibilityAudit(a11ySnapshot)
assert.ok(a11yIssues.some((i) => i.property === "tapTarget"), "expected tapTarget issue")
assert.ok(a11yIssues.some((i) => i.property === "identifier"), "expected missing identifier issue")

// The well-formed primary snapshot has no accessibility issues.
assert.equal(runAccessibilityAudit(snapshot).length, 0)

// 4. Storage round-trips the latest snapshot via an atomic write.
const dir = fs.mkdtempSync(path.join(os.tmpdir(), "dg-storage-"))
const storage = new SnapshotStorage(dir, 3)
await storage.save(snapshot)
const latest = await storage.getLatest()
assert.ok(latest, "expected a latest snapshot")
assert.equal(latest?.screen.name, "SettingsView")
assert.ok(fs.existsSync(path.join(dir, "latest.json")), "latest.json should exist")
fs.rmSync(dir, { recursive: true, force: true })

// 5. Report renders the issues for the primary snapshot.
const report = generateMarkdownReport(snapshot, issues)
assert.ok(report.includes("SettingsView"))
assert.ok(report.includes("settings.save_button"))
assert.ok(report.includes("height mismatch"))
assert.ok(report.includes("backgroundColor mismatch"))

console.log("DesignGuard bridge tests passed")

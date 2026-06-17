import assert from "node:assert";
import { compareWithContracts } from "../src/tools/compareWithContracts.js";
import { runAccessibilityAudit } from "../src/tools/accessibilityAudit.js";
import { generateMarkdownReport } from "../src/tools/reportGenerator.js";
const snapshot = {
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
};
const issues = compareWithContracts(snapshot, {
    "Button/Primary/Large": {
        height: 52,
        cornerRadius: 12,
        backgroundColor: "color.primary"
    }
}, { "color.primary": "#7048E8" });
assert.equal(issues.length, 2);
assert.equal(issues[0].property, "height");
assert.equal(issues[1].property, "backgroundColor");
const accessibilityIssues = runAccessibilityAudit(snapshot);
assert.equal(accessibilityIssues.length, 0);
const report = generateMarkdownReport(snapshot, issues);
assert.ok(report.includes("SettingsView"));
assert.ok(report.includes("settings.save_button"));
console.log("DesignGuard bridge tests passed");

import XCTest
@testable import DesignGuardKit

final class DesignGuardKitTests: XCTestCase {
    func testSnapshotEncodesToJSON() throws {
        let snapshot = DGRuntimeSnapshot(
            sessionId: "test-session",
            app: .init(bundleId: "com.example.demo", version: "1.0", build: "1"),
            device: .init(name: "iPhone", systemName: "iOS", systemVersion: "18.0", scale: 3),
            screen: .init(name: "SettingsView", route: "settings"),
            elements: [
                .init(
                    id: "settings.save_button",
                    component: "Button/Primary/Large",
                    type: "UIButton",
                    text: "Save",
                    frame: .init(x: 16, y: 640, width: 343, height: 48),
                    font: .init(familyName: "SF Pro", pointSize: 16, weight: "semibold", token: "font.button"),
                    colors: .init(background: "#6C3DF4", text: "#FFFFFF", tint: nil),
                    cornerRadius: 12,
                    accessibility: .init(identifier: "settings.save_button", label: "Save", traits: nil, isAccessibilityElement: true),
                    source: .init(file: "SettingsView.swift", line: 42),
                    tokens: [.color("color.primary"), .font("font.button")]
                )
            ],
            screenshot: nil
        )

        let json = try DGJSONExporter.string(snapshot)
        XCTAssertTrue(json.contains("settings.save_button"))

        // Decode round-trip rather than asserting on raw JSON text: on Linux,
        // swift-corelibs-Foundation escapes "/" as "\/", so a substring check for
        // "Button/Primary/Large" is not portable. Decoding normalizes it.
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decoded = try decoder.decode(DGRuntimeSnapshot.self, from: Data(json.utf8))
        XCTAssertEqual(decoded.elements.first?.id, "settings.save_button")
        XCTAssertEqual(decoded.elements.first?.component, "Button/Primary/Large")
    }
}

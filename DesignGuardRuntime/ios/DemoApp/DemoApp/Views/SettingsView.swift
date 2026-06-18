import SwiftUI
#if DEBUG
import DesignGuardKit
#endif

struct SettingsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Settings")
                .font(.largeTitle.bold())

            Text("Runtime UI context demo")
                .font(.body)
                .foregroundStyle(.secondary)

            Spacer()

            // Intentionally broken primary button, matching the task snippet:
            // height 48 where the contract expects 52, and a background that
            // differs from `color.primary` (#6C3DF4 vs #7048E8). The button is
            // UIKit-backed (see DSButton) so DesignGuard reads its real
            // height/color at runtime.
            DSButton(title: "Save") {}
            .frame(maxWidth: .infinity)
            .frame(height: 48) // contract expects 52
            #if DEBUG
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
            #endif

            // Pure-SwiftUI variant rendered to spec, included to show how SwiftUI
            // introspection differs: its background/corner-radius are applied via
            // layers SwiftUI does not expose, so they scan as null / 0. It uses a
            // non-contracted component on purpose, so that introspection gap does
            // not produce a misleading "mismatch" in the report — the gap is
            // visible directly in the snapshot JSON instead.
            DSButtonSwiftUI(title: "Save (SwiftUI)")
            #if DEBUG
            .dgAgentContext(
                id: "settings.save_button_swiftui",
                component: "Button/Preview/SwiftUI",
                tokens: [
                    .color("color.primary"),
                    .font("font.button"),
                    .radius("radius.m")
                ]
            )
            #endif
        }
        .padding(16)
    }
}

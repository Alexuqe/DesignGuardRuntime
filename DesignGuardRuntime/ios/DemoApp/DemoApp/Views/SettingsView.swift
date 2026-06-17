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

            // Intentionally broken primary button (UIKit-backed so DesignGuard
            // reads its real height/color): height 48 where the contract expects
            // 52, and color #6C3DF4 where the token color.primary is #7048E8.
            DSButton(
                title: "Save",
                backgroundColor: Color(red: 0.424, green: 0.239, blue: 0.957), // #6C3DF4
                cornerRadius: 12
            )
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

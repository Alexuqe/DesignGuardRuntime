import SwiftUI
#if DEBUG
import DesignGuardKit
#endif

struct DSButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 48) // Intentional mismatch: contract expects 52
                .background(Color(red: 0.424, green: 0.239, blue: 0.957)) // Intentional mismatch
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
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
    }
}

import SwiftUI

struct SettingsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Settings")
                .font(.largeTitle.bold())

            Text("Runtime UI context demo")
                .font(.body)
                .foregroundStyle(.secondary)

            Spacer()

            DSButton(title: "Save") {}
        }
        .padding(16)
    }
}

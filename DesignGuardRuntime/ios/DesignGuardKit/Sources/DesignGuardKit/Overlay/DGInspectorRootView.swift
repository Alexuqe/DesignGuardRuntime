import Foundation

#if canImport(SwiftUI) && canImport(UIKit)
import SwiftUI

struct DGInspectorRootView: View {
    weak var session: DGSession?
    @State private var isExpanded = false
    @State private var latestSummary = "No scan yet"

    var body: some View {
        VStack {
            Spacer()
            HStack {
                Spacer()
                VStack(alignment: .trailing, spacing: 8) {
                    if isExpanded {
                        Text(latestSummary)
                            .font(.caption)
                            .padding(10)
                            .background(.thinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    Button(action: scan) {
                        Text(isExpanded ? "Scan" : "DG")
                            .font(.caption.bold())
                            .frame(width: isExpanded ? 72 : 44, height: 44)
                            .background(.black.opacity(0.78))
                            .foregroundStyle(.white)
                            .clipShape(Capsule())
                    }
                    .simultaneousGesture(
                        LongPressGesture(minimumDuration: 0.4).onEnded { _ in
                            isExpanded.toggle()
                        }
                    )
                }
                .padding(16)
            }
        }
        .allowsHitTesting(true)
    }

    private func scan() {
        Task { @MainActor in
            guard let session else { return }
            let snapshot = await session.makeSnapshot()
            latestSummary = "Elements: \(snapshot.elements.count)"

            if let bridgeURL = session.configuration.bridgeURL {
                do {
                    try await DGBridgeClient(baseURL: bridgeURL).upload(snapshot: snapshot, screenshotBase64: nil)
                    latestSummary += " • sent"
                } catch {
                    latestSummary += " • bridge error"
                    DGLogger.log("Bridge upload failed: \(error)")
                }
            }
        }
    }
}
#endif

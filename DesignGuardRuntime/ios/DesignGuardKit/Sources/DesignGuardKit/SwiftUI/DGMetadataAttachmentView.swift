import Foundation

#if canImport(SwiftUI) && canImport(UIKit)
import SwiftUI
import UIKit

struct DGMetadataAttachmentView: UIViewRepresentable {
    let value: DGAgentContextValue

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        view.isUserInteractionEnabled = false
        view.dgMetadata = .init(
            id: value.id,
            component: value.component,
            tokens: value.tokens,
            source: value.source
        )
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        uiView.dgMetadata = .init(
            id: value.id,
            component: value.component,
            tokens: value.tokens,
            source: value.source
        )
    }
}
#endif

import SwiftUI
import UIKit

/// UIKit-backed design-system button.
///
/// Because it renders through a real `UIView`, DesignGuard can read its true
/// `backgroundColor`, `layer.cornerRadius`, font and title at runtime. A pure
/// SwiftUI button does not reliably expose those through public UIKit APIs, so
/// this variant is what drives the deterministic end-to-end report.
struct DSButton: UIViewRepresentable {
    let title: String
    let backgroundColor: Color
    let cornerRadius: CGFloat
    var action: () -> Void = {}

    func makeUIView(context: Context) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = UIColor(backgroundColor)
        button.layer.cornerRadius = cornerRadius
        button.clipsToBounds = true
        button.addTarget(context.coordinator, action: #selector(Coordinator.handleTap), for: .touchUpInside)
        return button
    }

    func updateUIView(_ uiView: UIButton, context: Context) {
        uiView.setTitle(title, for: .normal)
        uiView.backgroundColor = UIColor(backgroundColor)
        uiView.layer.cornerRadius = cornerRadius
        context.coordinator.action = action
    }

    func makeCoordinator() -> Coordinator { Coordinator(action: action) }

    final class Coordinator: NSObject {
        var action: () -> Void
        init(action: @escaping () -> Void) { self.action = action }
        @objc func handleTap() { action() }
    }
}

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
    // The demo's primary button intentionally ships the WRONG values so the
    // bridge report has something to find: background #6C3DF4 instead of the
    // `color.primary` token (#7048E8). Because the button is UIKit-backed, this
    // color is read back at runtime (unlike a pure-SwiftUI `.background(...)`,
    // which DesignGuard cannot reliably introspect). Defaults let the call site
    // read as `DSButton(title: "Save") {}`.
    var backgroundColor: Color = Color(red: 0.424, green: 0.239, blue: 0.957) // #6C3DF4
    var cornerRadius: CGFloat = 12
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

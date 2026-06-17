import Foundation

#if canImport(UIKit) && canImport(SwiftUI)
import UIKit
import SwiftUI

@MainActor
final class DGOverlayController: DGOverlayControlling {
    private weak var session: DGSession?
    private var overlayWindow: UIWindow?

    init(session: DGSession) {
        self.session = session
    }

    func start() {
        guard let windowScene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive })
        else {
            DGLogger.log("No active UIWindowScene for overlay")
            return
        }

        let window = DGOverlayWindow(windowScene: windowScene)
        let controller = UIHostingController(rootView: DGInspectorRootView(session: session))
        controller.view.backgroundColor = .clear
        window.rootViewController = controller
        window.isHidden = false
        overlayWindow = window
    }

    func stop() {
        overlayWindow?.isHidden = true
        overlayWindow = nil
    }
}

final class DGOverlayWindow: UIWindow {
    override init(windowScene: UIWindowScene) {
        super.init(windowScene: windowScene)
        windowLevel = .alert + 1
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // The overlay spans the whole screen but must never swallow touches meant for
    // the app underneath. Only forward touches that land on an actual overlay
    // control; empty (transparent) areas return nil so the event falls through to
    // the app's key window.
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard let hitView = super.hitTest(point, with: event) else { return nil }
        if hitView == self || hitView == rootViewController?.view {
            return nil
        }
        return hitView
    }
}
#endif

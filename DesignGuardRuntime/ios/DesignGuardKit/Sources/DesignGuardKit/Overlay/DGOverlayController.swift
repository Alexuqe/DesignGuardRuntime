import Foundation

#if canImport(UIKit) && canImport(SwiftUI)
import UIKit
import SwiftUI

@MainActor
final class DGOverlayController: DGOverlayControlling {
    private weak var session: DGSession?
    private var overlayWindow: UIWindow?
    private var activationObserver: NSObjectProtocol?

    init(session: DGSession) {
        self.session = session
    }

    func start() {
        // Attach right away when a foreground scene already exists. When
        // `DesignGuard.start()` is called from `App.init()` there is typically no
        // active `UIWindowScene` yet, so fall back to attaching as soon as one
        // activates — otherwise the overlay would silently never appear.
        if attachIfPossible() { return }

        DGLogger.log("No active UIWindowScene yet; waiting for scene activation")
        activationObserver = NotificationCenter.default.addObserver(
            forName: UIScene.didActivateNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                if self.attachIfPossible() {
                    self.removeActivationObserver()
                }
            }
        }
    }

    func stop() {
        removeActivationObserver()
        overlayWindow?.isHidden = true
        overlayWindow = nil
    }

    // MARK: - Private

    @discardableResult
    private func attachIfPossible() -> Bool {
        guard overlayWindow == nil else { return true }

        guard let windowScene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive })
        else {
            return false
        }

        let window = DGOverlayWindow(windowScene: windowScene)
        let controller = UIHostingController(rootView: DGInspectorRootView(session: session))
        controller.view.backgroundColor = .clear
        window.rootViewController = controller
        // Show the overlay but never make it the key window, so runtime scans read
        // the host app's key window (real content), not this overlay.
        window.isHidden = false
        overlayWindow = window
        return true
    }

    private func removeActivationObserver() {
        if let activationObserver {
            NotificationCenter.default.removeObserver(activationObserver)
            self.activationObserver = nil
        }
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

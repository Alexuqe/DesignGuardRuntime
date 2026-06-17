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
}
#endif

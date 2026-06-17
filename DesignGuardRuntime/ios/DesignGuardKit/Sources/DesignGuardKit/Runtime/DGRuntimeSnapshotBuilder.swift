import Foundation

#if canImport(UIKit)
import UIKit

@MainActor
public final class DGRuntimeSnapshotBuilder {
    private let session: DGSession

    public init(session: DGSession) {
        self.session = session
    }

    public func makeSnapshot(screenName: String, route: String?) -> DGRuntimeSnapshot {
        let window = UIApplication.shared.dgKeyWindow
        let views = DGViewHierarchyScanner().scan(window: window)
        let elementBuilder = DGElementSnapshotBuilder()
        let elements = views.compactMap { elementBuilder.makeSnapshot(for: $0, in: window) }

        return DGRuntimeSnapshot(
            sessionId: session.id,
            app: makeAppInfo(),
            device: makeDeviceInfo(),
            screen: .init(name: screenName, route: route),
            elements: elements,
            screenshot: nil
        )
    }

    private func makeAppInfo() -> DGAppInfo {
        let bundle = Bundle.main
        return DGAppInfo(
            bundleId: bundle.bundleIdentifier ?? "unknown",
            version: bundle.infoDictionary?["CFBundleShortVersionString"] as? String,
            build: bundle.infoDictionary?["CFBundleVersion"] as? String
        )
    }

    private func makeDeviceInfo() -> DGDeviceInfo {
        let device = UIDevice.current
        return DGDeviceInfo(
            name: device.name,
            systemName: device.systemName,
            systemVersion: device.systemVersion,
            scale: Double(UIScreen.main.scale)
        )
    }
}

private extension UIApplication {
    var dgKeyWindow: UIWindow? {
        connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }
}
#endif

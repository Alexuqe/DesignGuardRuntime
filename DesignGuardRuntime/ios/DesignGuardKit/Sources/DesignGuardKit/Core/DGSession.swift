import Foundation

@MainActor
public final class DGSession {
    public let id: String
    public let configuration: DGConfiguration

    private var overlayController: DGOverlayControlling?

    public init(configuration: DGConfiguration) {
        self.id = UUID().uuidString
        self.configuration = configuration
    }

    public func start() {
        DGLogger.log("Session started: \(id)")
        #if canImport(UIKit)
        if configuration.isOverlayEnabled {
            overlayController = DGOverlayController(session: self)
            overlayController?.start()
        }
        #endif
    }

    public func stop() {
        overlayController?.stop()
        overlayController = nil
        DGLogger.log("Session stopped: \(id)")
    }

    public func makeSnapshot(screenName: String = "CurrentScreen", route: String? = nil) async -> DGRuntimeSnapshot {
        #if canImport(UIKit)
        return DGRuntimeSnapshotBuilder(session: self).makeSnapshot(screenName: screenName, route: route)
        #else
        return DGRuntimeSnapshot(
            sessionId: id,
            app: .init(bundleId: "unknown", version: nil, build: nil),
            device: .init(name: "unknown", systemName: "unknown", systemVersion: "unknown", scale: 1),
            screen: .init(name: screenName, route: route),
            elements: [],
            screenshot: nil
        )
        #endif
    }
}

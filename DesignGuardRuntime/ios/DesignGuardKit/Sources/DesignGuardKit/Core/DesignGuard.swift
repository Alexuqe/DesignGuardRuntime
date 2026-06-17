import Foundation

@MainActor
public enum DesignGuard {
    private static var session: DGSession?

    public static var currentSession: DGSession? { session }

    public static func start(configuration: DGConfiguration) {
        guard session == nil else {
            DGLogger.log("Session already running")
            return
        }

        let newSession = DGSession(configuration: configuration)
        session = newSession
        newSession.start()
    }

    public static func stop() {
        session?.stop()
        session = nil
    }

    public static func scan(screenName: String = "CurrentScreen", route: String? = nil) async -> DGRuntimeSnapshot? {
        guard let session else {
            DGLogger.log("Cannot scan without active session")
            return nil
        }
        return await session.makeSnapshot(screenName: screenName, route: route)
    }
}

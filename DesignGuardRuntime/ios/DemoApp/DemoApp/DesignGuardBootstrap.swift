import Foundation
#if DEBUG
import DesignGuardKit
#endif

enum DesignGuardBootstrap {
    static func start() {
        #if DEBUG
        DesignGuard.start(
            configuration: .init(
                projectId: "demo-ios",
                environment: .debug,
                bridgeURL: URL(string: "http://localhost:4545")
            )
        )
        #endif
    }
}

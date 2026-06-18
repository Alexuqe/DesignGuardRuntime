import Foundation

public enum DGEnvironment: String, Codable, Sendable {
    case debug
    case staging
    case qa
}

public struct DGConfiguration: Sendable {
    public let projectId: String
    public let environment: DGEnvironment
    public let bridgeURL: URL?
    public let isOverlayEnabled: Bool

    public init(projectId: String, environment: DGEnvironment, bridgeURL: URL? = nil, isOverlayEnabled: Bool = true) {
        self.projectId = projectId
        self.environment = environment
        self.bridgeURL = bridgeURL
        self.isOverlayEnabled = isOverlayEnabled
    }
}

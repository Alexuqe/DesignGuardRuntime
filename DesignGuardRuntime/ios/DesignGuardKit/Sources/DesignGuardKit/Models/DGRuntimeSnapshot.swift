import Foundation

public struct DGAppInfo: Codable, Equatable, Sendable {
    public let bundleId: String
    public let version: String?
    public let build: String?

    public init(bundleId: String, version: String?, build: String?) {
        self.bundleId = bundleId
        self.version = version
        self.build = build
    }
}

public struct DGDeviceInfo: Codable, Equatable, Sendable {
    public let name: String
    public let systemName: String
    public let systemVersion: String
    public let scale: Double

    public init(name: String, systemName: String, systemVersion: String, scale: Double) {
        self.name = name
        self.systemName = systemName
        self.systemVersion = systemVersion
        self.scale = scale
    }
}

public struct DGScreenInfo: Codable, Equatable, Sendable {
    public let name: String
    public let route: String?

    public init(name: String, route: String?) {
        self.name = name
        self.route = route
    }
}

public struct DGScreenshotInfo: Codable, Equatable, Sendable {
    public let fileName: String
    public let mimeType: String
    public let width: Double
    public let height: Double

    public init(fileName: String, mimeType: String, width: Double, height: Double) {
        self.fileName = fileName
        self.mimeType = mimeType
        self.width = width
        self.height = height
    }
}

public struct DGRuntimeSnapshot: Codable, Equatable, Sendable {
    public let sessionId: String
    public let app: DGAppInfo
    public let device: DGDeviceInfo
    public let screen: DGScreenInfo
    public let elements: [DGElementSnapshot]
    public let screenshot: DGScreenshotInfo?
    public let createdAt: Date

    public init(
        sessionId: String,
        app: DGAppInfo,
        device: DGDeviceInfo,
        screen: DGScreenInfo,
        elements: [DGElementSnapshot],
        screenshot: DGScreenshotInfo?,
        createdAt: Date = Date()
    ) {
        self.sessionId = sessionId
        self.app = app
        self.device = device
        self.screen = screen
        self.elements = elements
        self.screenshot = screenshot
        self.createdAt = createdAt
    }
}

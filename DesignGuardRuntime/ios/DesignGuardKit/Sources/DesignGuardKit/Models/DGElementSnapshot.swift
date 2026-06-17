import Foundation

public struct DGFontInfo: Codable, Equatable, Sendable {
    public let familyName: String?
    public let pointSize: Double?
    public let weight: String?
    public let token: String?

    public init(familyName: String?, pointSize: Double?, weight: String?, token: String?) {
        self.familyName = familyName
        self.pointSize = pointSize
        self.weight = weight
        self.token = token
    }
}

public struct DGColorInfo: Codable, Equatable, Sendable {
    public let background: String?
    public let text: String?
    public let tint: String?

    public init(background: String?, text: String?, tint: String?) {
        self.background = background
        self.text = text
        self.tint = tint
    }
}

public struct DGAccessibilityInfo: Codable, Equatable, Sendable {
    public let identifier: String?
    public let label: String?
    public let traits: String?
    public let isAccessibilityElement: Bool?

    public init(identifier: String?, label: String?, traits: String?, isAccessibilityElement: Bool?) {
        self.identifier = identifier
        self.label = label
        self.traits = traits
        self.isAccessibilityElement = isAccessibilityElement
    }
}

public struct DGSourceLocation: Codable, Equatable, Sendable {
    public let file: String
    public let line: UInt

    public init(file: String, line: UInt) {
        self.file = file
        self.line = line
    }
}

public struct DGElementSnapshot: Codable, Equatable, Sendable {
    public let id: String?
    public let component: String?
    public let type: String
    public let text: String?
    public let frame: DGFrame
    public let font: DGFontInfo?
    public let colors: DGColorInfo?
    public let cornerRadius: Double?
    public let accessibility: DGAccessibilityInfo?
    public let source: DGSourceLocation?
    public let tokens: [DGTokenReference]

    public init(
        id: String?,
        component: String?,
        type: String,
        text: String?,
        frame: DGFrame,
        font: DGFontInfo?,
        colors: DGColorInfo?,
        cornerRadius: Double?,
        accessibility: DGAccessibilityInfo?,
        source: DGSourceLocation?,
        tokens: [DGTokenReference]
    ) {
        self.id = id
        self.component = component
        self.type = type
        self.text = text
        self.frame = frame
        self.font = font
        self.colors = colors
        self.cornerRadius = cornerRadius
        self.accessibility = accessibility
        self.source = source
        self.tokens = tokens
    }
}

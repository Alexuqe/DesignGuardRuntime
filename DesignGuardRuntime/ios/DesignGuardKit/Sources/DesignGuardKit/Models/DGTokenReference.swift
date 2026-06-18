import Foundation

public enum DGTokenKind: String, Codable, Sendable {
    case color
    case font
    case radius
    case spacing
    case size
    case unknown
}

public struct DGTokenReference: Codable, Equatable, Sendable {
    public let kind: DGTokenKind
    public let name: String

    public init(kind: DGTokenKind, name: String) {
        self.kind = kind
        self.name = name
    }

    public static func color(_ name: String) -> DGTokenReference { .init(kind: .color, name: name) }
    public static func font(_ name: String) -> DGTokenReference { .init(kind: .font, name: name) }
    public static func radius(_ name: String) -> DGTokenReference { .init(kind: .radius, name: name) }
    public static func spacing(_ name: String) -> DGTokenReference { .init(kind: .spacing, name: name) }
    public static func size(_ name: String) -> DGTokenReference { .init(kind: .size, name: name) }
}

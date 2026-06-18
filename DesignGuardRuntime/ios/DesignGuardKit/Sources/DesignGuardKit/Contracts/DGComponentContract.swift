import Foundation

public struct DGComponentContract: Codable, Equatable, Sendable {
    public let component: String
    public let height: Double?
    public let minWidth: Double?
    public let minHeight: Double?
    public let cornerRadius: Double?
    public let backgroundColorToken: String?
    public let textColorToken: String?
    public let fontToken: String?

    public init(
        component: String,
        height: Double? = nil,
        minWidth: Double? = nil,
        minHeight: Double? = nil,
        cornerRadius: Double? = nil,
        backgroundColorToken: String? = nil,
        textColorToken: String? = nil,
        fontToken: String? = nil
    ) {
        self.component = component
        self.height = height
        self.minWidth = minWidth
        self.minHeight = minHeight
        self.cornerRadius = cornerRadius
        self.backgroundColorToken = backgroundColorToken
        self.textColorToken = textColorToken
        self.fontToken = fontToken
    }
}

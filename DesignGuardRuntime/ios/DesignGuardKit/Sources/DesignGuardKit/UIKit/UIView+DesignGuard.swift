import Foundation

#if canImport(UIKit)
import UIKit
import ObjectiveC

public struct DGViewMetadata: Codable, Equatable, Sendable {
    public let id: String?
    public let component: String?
    public let tokens: [DGTokenReference]
    public let source: DGSourceLocation?

    public init(id: String?, component: String?, tokens: [DGTokenReference] = [], source: DGSourceLocation? = nil) {
        self.id = id
        self.component = component
        self.tokens = tokens
        self.source = source
    }
}

private var dgMetadataKey: UInt8 = 0

public extension UIView {
    var dgMetadata: DGViewMetadata? {
        get { objc_getAssociatedObject(self, &dgMetadataKey) as? DGViewMetadata }
        set { objc_setAssociatedObject(self, &dgMetadataKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    func dgSetContext(
        id: String,
        component: String,
        tokens: [DGTokenReference] = [],
        file: StaticString = #fileID,
        line: UInt = #line
    ) {
        accessibilityIdentifier = id
        dgMetadata = DGViewMetadata(
            id: id,
            component: component,
            tokens: tokens,
            source: .init(file: "\(file)", line: line)
        )
    }
}
#endif

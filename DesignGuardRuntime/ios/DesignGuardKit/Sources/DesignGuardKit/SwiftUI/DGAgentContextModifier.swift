import Foundation

#if canImport(SwiftUI)
import SwiftUI

public struct DGAgentContextValue: Codable, Equatable, Sendable {
    public let id: String
    public let component: String
    public let tokens: [DGTokenReference]
    public let source: DGSourceLocation

    public init(id: String, component: String, tokens: [DGTokenReference], source: DGSourceLocation) {
        self.id = id
        self.component = component
        self.tokens = tokens
        self.source = source
    }
}

public struct DGAgentContextModifier: ViewModifier {
    private let value: DGAgentContextValue

    public init(id: String, component: String, tokens: [DGTokenReference], file: String, line: UInt) {
        self.value = DGAgentContextValue(
            id: id,
            component: component,
            tokens: tokens,
            source: .init(file: file, line: line)
        )
    }

    public func body(content: Content) -> some View {
        content
            .accessibilityIdentifier(value.id)
            #if canImport(UIKit)
            .background(DGMetadataAttachmentView(value: value))
            #endif
    }
}

public extension View {
    func dgAgentContext(
        id: String,
        component: String,
        tokens: [DGTokenReference] = [],
        file: StaticString = #fileID,
        line: UInt = #line
    ) -> some View {
        modifier(
            DGAgentContextModifier(
                id: id,
                component: component,
                tokens: tokens,
                file: "\(file)",
                line: line
            )
        )
    }
}
#endif

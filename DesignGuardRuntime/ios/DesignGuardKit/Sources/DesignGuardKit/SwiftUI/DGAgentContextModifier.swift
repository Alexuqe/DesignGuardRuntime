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
            .background(geometryPublisher)
            #endif
    }

    #if canImport(UIKit)
    // A zero-cost, non-interactive probe that reports the annotated view's frame
    // (in global/window space) into the registry whenever it appears or changes.
    private var geometryPublisher: some View {
        GeometryReader { proxy in
            let frame = proxy.frame(in: .global)
            Color.clear
                .onAppear { register(frame) }
                .onChange(of: frame) { newFrame in register(newFrame) }
                .onDisappear { Task { @MainActor in DGSwiftUIMetadataRegistry.shared.remove(id: value.id) } }
        }
    }

    private func register(_ frame: CGRect) {
        Task { @MainActor in
            DGSwiftUIMetadataRegistry.shared.update(value, frameInWindow: frame)
        }
    }
    #endif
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

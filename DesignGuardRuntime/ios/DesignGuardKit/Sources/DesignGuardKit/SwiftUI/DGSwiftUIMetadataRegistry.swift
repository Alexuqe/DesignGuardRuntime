import Foundation

#if canImport(SwiftUI) && canImport(UIKit)
import UIKit

/// Process-wide registry that remembers the semantic metadata a developer
/// attaches to SwiftUI views via `.dgAgentContext(...)`, together with the
/// view's last known frame in window coordinates.
///
/// SwiftUI does not expose its rendered `UIView` to us directly, so we cannot
/// hang metadata on the view the way we do for UIKit. Instead each annotated
/// view publishes its identity + geometry here, and the snapshot builder later
/// merges these entries with the real UIKit view hierarchy (matching by frame)
/// to recover runtime visual properties.
@MainActor
public final class DGSwiftUIMetadataRegistry {
    public static let shared = DGSwiftUIMetadataRegistry()

    public struct Entry: Sendable {
        public let value: DGAgentContextValue
        public var frameInWindow: CGRect
        public var updatedAt: Date
    }

    private var entries: [String: Entry] = [:]

    private init() {}

    /// Insert or update the entry for a given metadata id.
    public func update(_ value: DGAgentContextValue, frameInWindow: CGRect) {
        entries[value.id] = Entry(value: value, frameInWindow: frameInWindow, updatedAt: Date())
    }

    /// Drop an entry when its view leaves the hierarchy so stale items from a
    /// previous screen do not leak into the next snapshot.
    public func remove(id: String) {
        entries.removeValue(forKey: id)
    }

    /// All currently registered entries, most-recently-updated first.
    public func currentEntries() -> [Entry] {
        entries.values.sorted { $0.updatedAt > $1.updatedAt }
    }

    public func reset() {
        entries.removeAll()
    }
}
#endif

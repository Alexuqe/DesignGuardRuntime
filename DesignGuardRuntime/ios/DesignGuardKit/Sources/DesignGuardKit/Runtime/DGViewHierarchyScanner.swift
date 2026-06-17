import Foundation

#if canImport(UIKit)
import UIKit

@MainActor
public final class DGViewHierarchyScanner {
    public init() {}

    public func scan(window: UIWindow?) -> [UIView] {
        guard let root = window else { return [] }
        return flatten(root)
    }

    private func flatten(_ view: UIView) -> [UIView] {
        [view] + view.subviews.flatMap { flatten($0) }
    }
}
#endif

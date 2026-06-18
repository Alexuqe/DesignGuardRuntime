import Foundation

/// Pure-Foundation geometry helpers used to match SwiftUI metadata frames to the
/// rendered UIKit view frames during snapshot merging.
///
/// This is intentionally free of UIKit/CoreGraphics so the core matching logic
/// is unit-testable on any platform (including Linux CI) without an iOS
/// Simulator. The UIKit layer converts its `CGRect`s to `DGFrame` and calls in.
public enum DGGeometry {
    /// Intersection-over-union of two frames expressed in the same coordinate
    /// space. Returns 0 when they do not overlap and 1 when they are identical.
    public static func intersectionOverUnion(_ a: DGFrame, _ b: DGFrame) -> Double {
        let interLeft = max(a.x, b.x)
        let interTop = max(a.y, b.y)
        let interRight = min(a.x + a.width, b.x + b.width)
        let interBottom = min(a.y + a.height, b.y + b.height)

        let interWidth = interRight - interLeft
        let interHeight = interBottom - interTop
        guard interWidth > 0, interHeight > 0 else { return 0 }

        let intersectionArea = interWidth * interHeight
        let unionArea = a.width * a.height + b.width * b.height - intersectionArea
        guard unionArea > 0 else { return 0 }
        return intersectionArea / unionArea
    }
}

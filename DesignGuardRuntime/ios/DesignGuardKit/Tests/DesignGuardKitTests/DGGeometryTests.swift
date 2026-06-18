import XCTest
@testable import DesignGuardKit

final class DGGeometryTests: XCTestCase {
    func testIdenticalFramesHaveIoUOfOne() {
        let frame = DGFrame(x: 16, y: 640, width: 343, height: 48)
        XCTAssertEqual(DGGeometry.intersectionOverUnion(frame, frame), 1.0, accuracy: 0.0001)
    }

    func testDisjointFramesHaveIoUOfZero() {
        let a = DGFrame(x: 0, y: 0, width: 10, height: 10)
        let b = DGFrame(x: 100, y: 100, width: 10, height: 10)
        XCTAssertEqual(DGGeometry.intersectionOverUnion(a, b), 0.0, accuracy: 0.0001)
    }

    func testTouchingFramesDoNotOverlap() {
        let a = DGFrame(x: 0, y: 0, width: 10, height: 10)
        let b = DGFrame(x: 10, y: 0, width: 10, height: 10)
        XCTAssertEqual(DGGeometry.intersectionOverUnion(a, b), 0.0, accuracy: 0.0001)
    }

    func testHalfOverlapHasKnownIoU() {
        // Two 10x10 squares overlapping in a 5x10 region.
        // intersection = 50, union = 100 + 100 - 50 = 150 -> 1/3.
        let a = DGFrame(x: 0, y: 0, width: 10, height: 10)
        let b = DGFrame(x: 5, y: 0, width: 10, height: 10)
        XCTAssertEqual(DGGeometry.intersectionOverUnion(a, b), 1.0 / 3.0, accuracy: 0.0001)
    }

    func testContainedFrameRatioIsAreaRatio() {
        // Inner 5x5 fully inside outer 10x10: intersection = 25, union = 100 -> 0.25.
        let outer = DGFrame(x: 0, y: 0, width: 10, height: 10)
        let inner = DGFrame(x: 2, y: 2, width: 5, height: 5)
        XCTAssertEqual(DGGeometry.intersectionOverUnion(outer, inner), 0.25, accuracy: 0.0001)
    }

    func testZeroSizedFrameIsSafe() {
        let a = DGFrame(x: 0, y: 0, width: 0, height: 0)
        let b = DGFrame(x: 0, y: 0, width: 10, height: 10)
        XCTAssertEqual(DGGeometry.intersectionOverUnion(a, b), 0.0, accuracy: 0.0001)
    }
}

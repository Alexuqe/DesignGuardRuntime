import Foundation

#if canImport(UIKit)
import UIKit

@MainActor
public final class DGRuntimeSnapshotBuilder {
    private let session: DGSession

    public init(session: DGSession) {
        self.session = session
    }

    public func makeSnapshot(screenName: String, route: String?) -> DGRuntimeSnapshot {
        let window = UIApplication.shared.dgKeyWindow
        let allViews = DGViewHierarchyScanner().scan(window: window)
        let builder = DGElementSnapshotBuilder()

        var elements: [DGElementSnapshot] = []
        var usedViews = Set<ObjectIdentifier>()

        // 1. UIKit views explicitly annotated via `dgSetContext(...)`.
        for view in allViews where view.dgMetadata != nil {
            guard let element = builder.makeSnapshot(for: view, in: window) else { continue }
            elements.append(element)
            usedViews.insert(ObjectIdentifier(view))
        }

        // 2. SwiftUI views annotated via `.dgAgentContext(...)`, merged with the
        //    real rendered view found by frame matching.
        for entry in DGSwiftUIMetadataRegistry.shared.currentEntries() {
            let match = bestMatchingView(
                for: entry.frameInWindow,
                in: allViews,
                window: window,
                excluding: usedViews
            )
            if let match {
                usedViews.insert(ObjectIdentifier(match))
            }
            let element = builder.makeMergedSnapshot(
                metadata: entry.value,
                registryFrame: entry.frameInWindow,
                matchedView: match,
                window: window
            )
            elements.append(element)
        }

        return DGRuntimeSnapshot(
            sessionId: session.id,
            app: makeAppInfo(),
            device: makeDeviceInfo(),
            screen: .init(name: screenName, route: route),
            elements: elements,
            screenshot: nil
        )
    }

    // Pick the view whose window-space frame best overlaps the SwiftUI metadata
    // frame (highest intersection-over-union). Among near-equal matches, prefer a
    // view that actually exposes a background color so we recover real visuals.
    private func bestMatchingView(
        for target: CGRect,
        in views: [UIView],
        window: UIWindow?,
        excluding used: Set<ObjectIdentifier>
    ) -> UIView? {
        let minimumOverlap = 0.3
        var best: UIView?
        var bestScore = minimumOverlap

        for view in views {
            if used.contains(ObjectIdentifier(view)) { continue }
            guard !view.isHidden, view.alpha > 0.01 else { continue }
            let frame = view.convert(view.bounds, to: window)
            guard frame.width > 0, frame.height > 0 else { continue }

            let overlap = intersectionOverUnion(frame, target)
            if overlap < minimumOverlap { continue }

            // Score = overlap, with a small bonus for introspectable visuals so a
            // colored leaf wins ties over an invisible wrapper at the same frame.
            let score = overlap + (view.dgResolvedBackgroundColor != nil ? 0.05 : 0)
            if score > bestScore {
                bestScore = score
                best = view
            }
        }

        return best
    }

    private func intersectionOverUnion(_ a: CGRect, _ b: CGRect) -> Double {
        let intersection = a.intersection(b)
        guard !intersection.isNull, intersection.width > 0, intersection.height > 0 else { return 0 }
        let intersectionArea = Double(intersection.width * intersection.height)
        let unionArea = Double(a.width * a.height) + Double(b.width * b.height) - intersectionArea
        guard unionArea > 0 else { return 0 }
        return intersectionArea / unionArea
    }

    private func makeAppInfo() -> DGAppInfo {
        let bundle = Bundle.main
        return DGAppInfo(
            bundleId: bundle.bundleIdentifier ?? "unknown",
            version: bundle.infoDictionary?["CFBundleShortVersionString"] as? String,
            build: bundle.infoDictionary?["CFBundleVersion"] as? String
        )
    }

    private func makeDeviceInfo() -> DGDeviceInfo {
        let device = UIDevice.current
        return DGDeviceInfo(
            name: device.name,
            systemName: device.systemName,
            systemVersion: device.systemVersion,
            scale: Double(UIScreen.main.scale)
        )
    }
}

private extension UIApplication {
    var dgKeyWindow: UIWindow? {
        connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }
}
#endif

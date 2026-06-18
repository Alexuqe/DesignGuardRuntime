import Foundation

#if canImport(UIKit)
import UIKit

@MainActor
public final class DGElementSnapshotBuilder {
    public init() {}

    /// Build a snapshot for a single UIKit view that carries DesignGuard metadata
    /// (set via `dgSetContext`) or that we otherwise want to capture directly.
    public func makeSnapshot(for view: UIView, in window: UIWindow?) -> DGElementSnapshot? {
        guard !view.isHidden, view.alpha > 0.01 else { return nil }

        let metadata = view.dgMetadata
        let frame = view.convert(view.bounds, to: window)
        guard frame.width > 0, frame.height > 0 else { return nil }

        return DGElementSnapshot(
            id: metadata?.id ?? view.accessibilityIdentifier,
            component: metadata?.component,
            type: String(describing: type(of: view)),
            text: extractText(from: view),
            frame: dgFrame(frame),
            font: extractFont(from: view, metadata: metadata),
            colors: extractColors(from: view),
            cornerRadius: extractCornerRadius(from: view),
            accessibility: extractAccessibility(from: view),
            source: metadata?.source,
            tokens: metadata?.tokens ?? []
        )
    }

    /// Merge SwiftUI metadata (id/component/tokens/source/frame) with the real
    /// UIKit view that renders it, recovering runtime visual properties that
    /// SwiftUI does not expose directly. `matchedView` may be nil if no view
    /// could be associated with the metadata frame.
    func makeMergedSnapshot(
        metadata: DGAgentContextValue,
        registryFrame: CGRect,
        matchedView: UIView?,
        window: UIWindow?
    ) -> DGElementSnapshot {
        let renderedFrame = matchedView.map { $0.convert($0.bounds, to: window) }
        let frame = renderedFrame ?? registryFrame

        return DGElementSnapshot(
            id: metadata.id,
            component: metadata.component,
            type: matchedView.map { String(describing: type(of: $0)) } ?? "SwiftUIView",
            text: matchedView.flatMap { extractText(from: $0) },
            frame: dgFrame(frame),
            font: matchedView.flatMap { extractFont(from: $0, metadata: nil) }
                ?? fontFromTokens(metadata.tokens),
            colors: matchedView.flatMap { extractColors(from: $0) },
            cornerRadius: matchedView.flatMap { extractCornerRadius(from: $0) },
            accessibility: matchedView.map { extractAccessibility(from: $0) }
                ?? DGAccessibilityInfo(identifier: metadata.id, label: nil, traits: nil, isAccessibilityElement: nil),
            source: metadata.source,
            tokens: metadata.tokens
        )
    }

    // MARK: - Extraction

    private func extractText(from view: UIView) -> String? {
        if let label = view as? UILabel { return label.text }
        if let button = view as? UIButton { return button.title(for: .normal) ?? button.titleLabel?.text }
        if let textField = view as? UITextField { return textField.text ?? textField.placeholder }
        if let textView = view as? UITextView { return textView.text }
        // SwiftUI/UIKit composite: fall back to the first descendant label/button title.
        return firstText(in: view)
    }

    private func firstText(in view: UIView) -> String? {
        for subview in view.subviews {
            if let label = subview as? UILabel, let text = label.text, !text.isEmpty { return text }
            if let button = subview as? UIButton, let title = button.title(for: .normal) { return title }
            if let nested = firstText(in: subview) { return nested }
        }
        return nil
    }

    private func extractFont(from view: UIView, metadata: DGViewMetadata?) -> DGFontInfo? {
        let font: UIFont? = resolveFont(in: view)
        let token = metadata?.tokens.first(where: { $0.kind == .font })?.name

        guard let font else {
            return token.map { DGFontInfo(familyName: nil, pointSize: nil, weight: nil, token: $0) }
        }

        return DGFontInfo(
            familyName: font.familyName,
            pointSize: Double(font.pointSize),
            weight: nil,
            token: token
        )
    }

    private func resolveFont(in view: UIView) -> UIFont? {
        if let label = view as? UILabel { return label.font }
        if let button = view as? UIButton { return button.titleLabel?.font }
        if let textField = view as? UITextField { return textField.font }
        if let textView = view as? UITextView { return textView.font }
        for subview in view.subviews {
            if let font = resolveFont(in: subview) { return font }
        }
        return nil
    }

    private func fontFromTokens(_ tokens: [DGTokenReference]) -> DGFontInfo? {
        guard let token = tokens.first(where: { $0.kind == .font })?.name else { return nil }
        return DGFontInfo(familyName: nil, pointSize: nil, weight: nil, token: token)
    }

    private func extractColors(from view: UIView) -> DGColorInfo? {
        let background = resolveBackgroundColor(of: view)?.dgHexString
        let text = resolveTextColor(of: view)?.dgHexString
        let tint = view.tintColor?.dgHexString

        if background == nil, text == nil, tint == nil { return nil }
        return DGColorInfo(background: background, text: text, tint: tint)
    }

    private func resolveTextColor(of view: UIView) -> UIColor? {
        if let label = view as? UILabel { return label.textColor }
        if let button = view as? UIButton { return button.titleColor(for: .normal) ?? button.titleLabel?.textColor }
        if let textField = view as? UITextField { return textField.textColor }
        if let textView = view as? UITextView { return textView.textColor }
        for subview in view.subviews {
            if let color = resolveTextColor(of: subview) { return color }
        }
        return nil
    }

    private func resolveBackgroundColor(of view: UIView) -> UIColor? {
        view.dgResolvedBackgroundColor
    }

    // Report the measured `layer.cornerRadius`, including a real `0`, so a UIKit
    // view that forgets a required radius is still flagged as a mismatch. "Not
    // measured" is represented at a higher level by passing no matched view
    // (cornerRadius stays nil only when there is nothing to read from).
    //
    // Note: SwiftUI `.clipShape` applies a mask layer, so its rounded corners
    // read as 0 here. The DemoApp's pure-SwiftUI variant is therefore not
    // contract-validated; see SettingsView.
    private func extractCornerRadius(from view: UIView) -> Double? {
        Double(view.layer.cornerRadius)
    }

    private func extractAccessibility(from view: UIView) -> DGAccessibilityInfo {
        DGAccessibilityInfo(
            identifier: view.accessibilityIdentifier,
            label: view.accessibilityLabel,
            traits: String(describing: view.accessibilityTraits),
            isAccessibilityElement: view.isAccessibilityElement
        )
    }

    private func dgFrame(_ rect: CGRect) -> DGFrame {
        DGFrame(
            x: Double(rect.origin.x),
            y: Double(rect.origin.y),
            width: Double(rect.width),
            height: Double(rect.height)
        )
    }
}
#endif

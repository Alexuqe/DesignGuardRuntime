import Foundation

#if canImport(UIKit)
import UIKit

@MainActor
public final class DGElementSnapshotBuilder {
    public init() {}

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
            frame: DGFrame(
                x: Double(frame.origin.x),
                y: Double(frame.origin.y),
                width: Double(frame.width),
                height: Double(frame.height)
            ),
            font: extractFont(from: view, metadata: metadata),
            colors: extractColors(from: view),
            cornerRadius: Double(view.layer.cornerRadius),
            accessibility: DGAccessibilityInfo(
                identifier: view.accessibilityIdentifier,
                label: view.accessibilityLabel,
                traits: String(describing: view.accessibilityTraits),
                isAccessibilityElement: view.isAccessibilityElement
            ),
            source: metadata?.source,
            tokens: metadata?.tokens ?? []
        )
    }

    private func extractText(from view: UIView) -> String? {
        if let label = view as? UILabel { return label.text }
        if let button = view as? UIButton { return button.title(for: .normal) ?? button.titleLabel?.text }
        if let textField = view as? UITextField { return textField.text ?? textField.placeholder }
        if let textView = view as? UITextView { return textView.text }
        return nil
    }

    private func extractFont(from view: UIView, metadata: DGViewMetadata?) -> DGFontInfo? {
        let font: UIFont?
        if let label = view as? UILabel {
            font = label.font
        } else if let button = view as? UIButton {
            font = button.titleLabel?.font
        } else if let textField = view as? UITextField {
            font = textField.font
        } else if let textView = view as? UITextView {
            font = textView.font
        } else {
            font = nil
        }

        guard let font else {
            let token = metadata?.tokens.first(where: { $0.kind == .font })?.name
            return token.map { DGFontInfo(familyName: nil, pointSize: nil, weight: nil, token: $0) }
        }

        return DGFontInfo(
            familyName: font.familyName,
            pointSize: Double(font.pointSize),
            weight: nil,
            token: metadata?.tokens.first(where: { $0.kind == .font })?.name
        )
    }

    private func extractColors(from view: UIView) -> DGColorInfo? {
        let textColor: UIColor?
        if let label = view as? UILabel {
            textColor = label.textColor
        } else if let button = view as? UIButton {
            textColor = button.titleColor(for: .normal) ?? button.titleLabel?.textColor
        } else if let textField = view as? UITextField {
            textColor = textField.textColor
        } else if let textView = view as? UITextView {
            textColor = textView.textColor
        } else {
            textColor = nil
        }

        return DGColorInfo(
            background: view.backgroundColor?.dgHexString,
            text: textColor?.dgHexString,
            tint: view.tintColor?.dgHexString
        )
    }
}
#endif

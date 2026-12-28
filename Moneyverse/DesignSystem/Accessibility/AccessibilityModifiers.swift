import SwiftUI

public extension View {
    /// Guarantees at least a 44 x 44 pt hit-testable interaction area without clipping text.
    func accessibleTapTarget(
        minWidth: CGFloat = AccessibilityConstants.minTapTargetSize,
        minHeight: CGFloat = AccessibilityConstants.minTapTargetSize
    ) -> some View {
        self
            .frame(minWidth: minWidth, minHeight: minHeight)
            .contentShape(Rectangle())
    }

    /// Groups child elements into a single logical VoiceOver element with clear label/value/hint.
    func accessibleCardElement(
        label: String,
        value: String? = nil,
        hint: String? = nil,
        isButton: Bool = false
    ) -> some View {
        self
            .accessibilityElement(children: .combine)
            .accessibilityLabel(label)
            .modifier(OptionalAccessibilityValueModifier(value: value))
            .modifier(OptionalAccessibilityHintModifier(hint: hint))
            .accessibilityAddTraits(isButton ? .isButton : [])
    }

    /// Formats a financial figure for VoiceOver so positive/negative deltas are spoken clearly.
    func accessibleFinancialValue(
        label: String,
        formattedAmount: String,
        sentimentDescription: String? = nil
    ) -> some View {
        let spokenValue = sentimentDescription.map { "\(formattedAmount), \($0)" } ?? formattedAmount
        return self
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
            .accessibilityValue(spokenValue)
    }
}

private struct OptionalAccessibilityValueModifier: ViewModifier {
    let value: String?

    func body(content: Content) -> some View {
        if let value {
            content.accessibilityValue(value)
        } else {
            content
        }
    }
}

private struct OptionalAccessibilityHintModifier: ViewModifier {
    let hint: String?

    func body(content: Content) -> some View {
        if let hint {
            content.accessibilityHint(hint)
        } else {
            content
        }
    }
}

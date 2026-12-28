import SwiftUI

/// Interactive choice card used in financial decision scenarios with selection feedback.
public struct DecisionCard: View {
    private let title: String
    private let description: String
    private let impactText: String?
    private let impactDirection: FinancialIndicator.Direction
    private let isSelected: Bool
    private let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        title: String,
        description: String,
        impactText: String? = nil,
        impactDirection: FinancialIndicator.Direction = .neutral,
        isSelected: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.description = description
        self.impactText = impactText
        self.impactDirection = impactDirection
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            StandardCard(
                borderColor: isSelected ? SemanticColors.accent : SemanticColors.border,
                backgroundColor: isSelected ? SemanticColors.surfaceElevated : SemanticColors.surface
            ) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundStyle(isSelected ? SemanticColors.accent : SemanticColors.textTertiary)
                            .accessibilityHidden(true)

                        VStack(alignment: .leading, spacing: 6) {
                            Text(title)
                                .moneyverseTypography(.cardTitle)
                                .foregroundStyle(SemanticColors.textPrimary)
                                .multilineTextAlignment(.leading)

                            Text(description)
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textSecondary)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Spacer(minLength: 0)
                    }

                    if let impactText {
                        HStack {
                            Spacer()
                            FinancialIndicator(impactText, direction: impactDirection)
                        }
                    }
                }
            }
        }
        .buttonStyle(PressFeedbackButtonStyle())
        .animation(
            MotionManager.animation(AnimationPresets.interactiveSpring, reduceMotion: reduceMotion),
            value: isSelected
        )
        .accessibleCardElement(
            label: title,
            value: isSelected ? "Selected" : "Not selected",
            hint: "Double tap to select this financial decision.",
            isButton: true
        )
    }
}

import SwiftUI

/// Accessible educational simulation disclaimer card with explicit user acknowledgement.
public struct DisclaimerCard: View {
    public static let disclaimerText =
        "All balances, transactions, scenarios, and financial outcomes in MONEYVERSE are fictional and intended for educational purposes only. This application does not provide financial advice or perform real financial transactions."

    @Binding private var isAcknowledged: Bool

    public init(isAcknowledged: Binding<Bool>) {
        self._isAcknowledged = isAcknowledged
    }

    public var body: some View {
        StandardCard(
            borderColor: isAcknowledged ? SemanticColors.positive.opacity(0.6) : SemanticColors.border
        ) {
            VStack(alignment: .leading, spacing: 14) {
                CategoryLabel("Simulation Notice", systemImage: "info.circle.fill", tint: SemanticColors.accent)

                Text(Self.disclaimerText)
                    .moneyverseTypography(.bodySecondary)
                    .foregroundStyle(SemanticColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                Button {
                    isAcknowledged.toggle()
                } label: {
                    HStack(alignment: .center, spacing: 12) {
                        Image(systemName: isAcknowledged ? "checkmark.square.fill" : "square")
                            .font(.title3)
                            .foregroundStyle(isAcknowledged ? SemanticColors.positive : SemanticColors.textSecondary)
                            .accessibilityHidden(true)

                        Text("I understand this is a fictional financial simulation for learning.")
                            .moneyverseTypography(.bodyPrimary)
                            .foregroundStyle(SemanticColors.textPrimary)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)

                        Spacer(minLength: 0)
                    }
                    .accessibleTapTarget()
                }
                .buttonStyle(PressFeedbackButtonStyle())
                .accessibilityLabel("Acknowledge simulation disclaimer")
                .accessibilityValue(isAcknowledged ? "Checked" : "Unchecked")
                .accessibilityHint("Required before entering the simulation.")
                .accessibilityAddTraits(.isButton)
            }
        }
    }
}

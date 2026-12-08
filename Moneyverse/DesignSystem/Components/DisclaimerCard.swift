import SwiftUI

/// Accessible educational simulation disclaimer card with explicit user acknowledgement.
public struct DisclaimerCard: View {
    private enum Layout {
        static let cornerRadius: CGFloat = 16
        static let padding: CGFloat = 18
        static let minToggleTapHeight: CGFloat = 44
    }

    public static let disclaimerText =
        "All balances, transactions, scenarios, and financial outcomes in MONEYVERSE are fictional and intended for educational purposes only. This application does not provide financial advice or perform real financial transactions."

    @Binding private var isAcknowledged: Bool

    public init(isAcknowledged: Binding<Bool>) {
        self._isAcknowledged = isAcknowledged
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "info.circle.fill")
                    .font(.headline)
                    .foregroundStyle(AppColors.accentGold)
                    .accessibilityHidden(true)

                Text("Simulation Notice")
                    .moneyverseMetadataStyle()
                    .foregroundStyle(AppColors.primaryText)
            }

            Text(Self.disclaimerText)
                .font(AppTypography.bodyRegular)
                .foregroundStyle(AppColors.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                isAcknowledged.toggle()
            } label: {
                HStack(alignment: .center, spacing: 12) {
                    Image(systemName: isAcknowledged ? "checkmark.square.fill" : "square")
                        .font(.title3)
                        .foregroundStyle(isAcknowledged ? AppColors.positiveGreen : AppColors.secondaryText)
                        .accessibilityHidden(true)

                    Text("I understand this is a fictional financial simulation for learning.")
                        .font(AppTypography.bodyMedium)
                        .foregroundStyle(AppColors.primaryText)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer(minLength: 0)
                }
                .frame(minHeight: Layout.minToggleTapHeight)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Acknowledge simulation disclaimer")
            .accessibilityValue(isAcknowledged ? "Checked" : "Unchecked")
            .accessibilityHint("Required before entering the simulation.")
            .accessibilityAddTraits(.isButton)
        }
        .padding(Layout.padding)
        .background(AppColors.secondarySurface)
        .overlay(
            RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous)
                .stroke(
                    isAcknowledged ? AppColors.positiveGreen.opacity(0.6) : AppColors.borderSubtle,
                    lineWidth: 1.2
                )
        )
        .clipShape(RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous))
    }
}

import SwiftUI

/// Primary visual focal point of the MONEYVERSE Dashboard: Available Cash.
public struct CashBalanceCard: View {
    private let summary: FinancialSummary

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(summary: FinancialSummary) {
        self.summary = summary
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center) {
                CategoryLabel("Available Cash", systemImage: "indianrupeesign.circle.fill", tint: BrandColors.gold)

                Spacer()

                if let delta = summary.cashDelta, !delta.isZero {
                    FinancialIndicator(
                        delta.formatted(showSign: true),
                        direction: delta.isPositive ? .positive : .negative
                    )
                } else {
                    StatusBadge("Simulated", systemImage: "sparkles", tone: .informational)
                }
            }

            Text(summary.availableCash.formatted())
                .moneyverseTypography(.balanceLarge)
                .foregroundStyle(BrandColors.ivory)
                .contentTransition(reduceMotion ? .identity : .numericText())

            HStack(spacing: 16) {
                Text("Starting balance: \(summary.initialBalance.formatted())")
                    .moneyverseTypography(.caption)
                    .foregroundStyle(BrandColors.mistNeutral)

                Spacer(minLength: 0)
            }

            if let movement = summary.recentMovementSummary {
                Text(movement)
                    .moneyverseTypography(.bodySecondary)
                    .foregroundStyle(BrandColors.ivory.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [BrandColors.navy, BrandColors.navyElevated],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(BrandColors.gold.opacity(0.35), lineWidth: 1.2)
        )
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: BrandColors.navy.opacity(0.18), radius: 16, x: 0, y: 8)
        .accessibleCardElement(
            label: "Available Cash",
            value: "\(summary.availableCash.formatted()), starting balance \(summary.initialBalance.formatted())"
        )
    }
}

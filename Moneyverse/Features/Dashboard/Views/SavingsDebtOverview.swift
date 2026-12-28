import SwiftUI

/// Separate Savings and Debt overview cards avoiding misleading percentages on zero baselines.
public struct SavingsDebtOverview: View {
    private let summary: FinancialSummary

    public init(summary: FinancialSummary) {
        self.summary = summary
    }

    public var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 12) {
                savingsCard
                debtCard
            }

            VStack(spacing: 12) {
                savingsCard
                debtCard
            }
        }
    }

    private var savingsCard: some View {
        StandardCard(padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Savings")
                        .moneyverseTypography(.metadataLabel)
                        .foregroundStyle(SemanticColors.textSecondary)

                    Spacer()

                    if let delta = summary.savingsDelta, !delta.isZero {
                        FinancialIndicator(
                            delta.formatted(showSign: true),
                            direction: delta.isPositive ? .positive : .negative
                        )
                    }
                }

                Text(summary.savings.formatted())
                    .moneyverseTypography(.currencyBalance)
                    .foregroundStyle(SemanticColors.textPrimary)

                FinancialProgressIndicator(
                    title: "Reserve Target",
                    currentAmount: summary.savings.formatted(),
                    targetAmount: summary.savingsTarget.formatted(),
                    progress: summary.savingsProgress
                )
            }
        }
    }

    private var debtCard: some View {
        StandardCard(padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Debt")
                        .moneyverseTypography(.metadataLabel)
                        .foregroundStyle(SemanticColors.textSecondary)

                    Spacer()

                    debtBadge
                }

                Text(summary.debt.formatted())
                    .moneyverseTypography(.currencyBalance)
                    .foregroundStyle(summary.debt.isPositive ? SemanticColors.negative : SemanticColors.textPrimary)

                Text(debtFootnote)
                    .moneyverseTypography(.caption)
                    .foregroundStyle(SemanticColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private var debtBadge: some View {
        switch summary.debtStatus {
        case .none:
            SuccessBadge(summary.debtStatus.rawValue)
        case .manageable:
            StatusBadge(summary.debtStatus.rawValue, tone: .warning)
        case .elevated, .critical:
            RiskBadge(summary.debtStatus.rawValue)
        }
    }

    private var debtFootnote: String {
        if let delta = summary.debtDelta, !delta.isZero {
            return "Change: \(delta.formatted(showSign: true))"
        }
        return summary.debt.isZero
            ? "No active liabilities recorded."
            : "Reducing debt improves your stability score."
    }
}

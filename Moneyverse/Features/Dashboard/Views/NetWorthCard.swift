import SwiftUI

/// Subordinate net worth overview showing Total Assets - Total Liabilities = Net Worth.
public struct NetWorthCard: View {
    private let summary: FinancialSummary

    public init(summary: FinancialSummary) {
        self.summary = summary
    }

    public var body: some View {
        StandardCard(padding: 18) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Net Worth")
                        .moneyverseTypography(.metadataLabel)
                        .foregroundStyle(SemanticColors.textSecondary)

                    Spacer()

                    Text(summary.netWorth.formatted())
                        .moneyverseTypography(.currencyBalance)
                        .foregroundStyle(SemanticColors.textPrimary)
                }

                Divider().overlay(SemanticColors.divider)

                AccessibleFinancialRow(
                    title: "Total Assets (Cash + Savings)",
                    value: summary.totalAssets.formatted(),
                    sentiment: summary.totalAssets.isPositive ? .positive : .neutral
                )

                AccessibleFinancialRow(
                    title: "Total Liabilities (Debt)",
                    value: summary.totalLiabilities.formatted(),
                    sentiment: summary.totalLiabilities.isPositive ? .negative : .neutral
                )
            }
        }
    }
}

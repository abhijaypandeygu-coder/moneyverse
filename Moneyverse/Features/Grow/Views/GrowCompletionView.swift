import SwiftUI

/// World 03 — GROW completion summary.
public struct GrowCompletionView: View {
    private let currentState: FinancialState
    private let onReturnToDashboard: () -> Void
    private let onExploreLab: () -> Void

    public init(
        currentState: FinancialState,
        onReturnToDashboard: @escaping () -> Void,
        onExploreLab: @escaping () -> Void
    ) {
        self.currentState = currentState
        self.onReturnToDashboard = onReturnToDashboard
        self.onExploreLab = onExploreLab
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            SuccessBadge("GROW Completed")

            Text("Growth Lab Complete")
                .moneyverseTypography(.worldHeadline)
                .foregroundStyle(SemanticColors.textPrimary)

            ElevatedCard {
                VStack(alignment: .leading, spacing: 12) {
                    AccessibleFinancialRow(
                        title: "Available Cash",
                        value: currentState.availableCash.formatted()
                    )
                    AccessibleFinancialRow(
                        title: "Savings Balance",
                        value: currentState.savings.formatted(),
                        sentiment: currentState.savings.isPositive ? .positive : .neutral
                    )
                    AccessibleFinancialRow(
                        title: "Net Worth",
                        value: currentState.netWorth.formatted()
                    )
                }
            }

            InsightCard(
                category: "Wealth-Building Principles",
                title: "Time, consistency, and real returns",
                explanation: "Compounding rewards time and regular contributions, while inflation reminds us to measure progress in real purchasing power.",
                sentiment: .positive
            )

            PrimaryButton("Return to Dashboard", systemImage: "house.fill", action: onReturnToDashboard)

            SecondaryButton("Revisit Growth Calculators", systemImage: "slider.horizontal.3", action: onExploreLab)
        }
    }
}

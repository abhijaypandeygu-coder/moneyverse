import SwiftUI

/// Step 6: End-of-month SURVIVE completion summary and educational reflection.
public struct SurviveCompletionView: View {
    private let finalState: FinancialState
    private let stability: FinancialStability
    private let learningOutcomes: [String]
    private let onReturnToDashboard: () -> Void
    private let onReplayScenario: () -> Void

    public init(
        finalState: FinancialState,
        stability: FinancialStability,
        learningOutcomes: [String],
        onReturnToDashboard: @escaping () -> Void,
        onReplayScenario: @escaping () -> Void
    ) {
        self.finalState = finalState
        self.stability = stability
        self.learningOutcomes = learningOutcomes
        self.onReturnToDashboard = onReturnToDashboard
        self.onReplayScenario = onReplayScenario
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            SuccessBadge("SURVIVE Completed")

            Text("Month Complete")
                .moneyverseTypography(.worldHeadline)
                .foregroundStyle(SemanticColors.textPrimary)

            ElevatedCard {
                VStack(alignment: .leading, spacing: 12) {
                    AccessibleFinancialRow(
                        title: "Remaining Cash",
                        value: finalState.availableCash.formatted(),
                        sentiment: finalState.availableCash.isPositive ? .positive : .neutral
                    )
                    AccessibleFinancialRow(
                        title: "Emergency Savings",
                        value: finalState.savings.formatted(),
                        sentiment: finalState.savings.isPositive ? .positive : .neutral
                    )
                    AccessibleFinancialRow(
                        title: "Outstanding Debt",
                        value: finalState.debt.formatted(),
                        sentiment: finalState.debt.isPositive ? .negative : .positive
                    )
                    Divider().overlay(SemanticColors.divider)
                    AccessibleFinancialRow(
                        title: "Final Net Worth",
                        value: finalState.netWorth.formatted()
                    )
                    AccessibleFinancialRow(
                        title: "Stability Score",
                        value: "\(stability.score)/100 (\(stability.category.rawValue))"
                    )
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                SectionHeader("Key Takeaways", eyebrow: "What You Learned")

                ForEach(learningOutcomes, id: \.self) { outcome in
                    InsightCard(
                        category: "Survival Principle",
                        title: outcome,
                        explanation: "Every decision throughout the month shaped your final liquidity and stability.",
                        sentiment: .positive
                    )
                }
            }

            PrimaryButton("Return to Dashboard", systemImage: "house.fill", action: onReturnToDashboard)

            SecondaryButton("Review Scenario from Start", systemImage: "arrow.clockwise", action: onReplayScenario)
        }
    }
}

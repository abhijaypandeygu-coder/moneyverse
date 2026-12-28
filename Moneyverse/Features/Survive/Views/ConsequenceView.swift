import SwiftUI

/// Dedicated consequence modal/panel explaining financial, budget, and stability impacts
/// strictly from Module 4 `DecisionOutcome` results.
public struct ConsequenceView: View {
    private let consequence: SurviveConsequence
    private let onContinue: () -> Void

    public init(consequence: SurviveConsequence, onContinue: @escaping () -> Void) {
        self.consequence = consequence
        self.onContinue = onContinue
    }

    public var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    CategoryLabel("Decision Consequence", systemImage: "point.3.connected.trianglepath.dotted")

                    Text(consequence.selectedOptionTitle)
                        .moneyverseTypography(.screenHeading)
                        .foregroundStyle(SemanticColors.textPrimary)

                    ElevatedCard {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Financial Impact")
                                    .moneyverseTypography(.cardTitle)
                                    .foregroundStyle(SemanticColors.textPrimary)
                                Spacer()
                                StatusBadge(consequence.budgetStatus.rawValue, tone: budgetTone)
                            }

                            AccessibleFinancialRow(
                                title: "Previous Cash",
                                value: consequence.outcome.previousSnapshot.cashBalance.formatted()
                            )
                            AccessibleFinancialRow(
                                title: "Updated Cash",
                                value: consequence.outcome.resultingSnapshot.cashBalance.formatted(),
                                sentiment: cashSentiment
                            )
                            AccessibleFinancialRow(
                                title: "Net Worth Change",
                                value: consequence.outcome.netWorthChange.formatted(showSign: true),
                                sentiment: consequence.outcome.netWorthChange.isNegative ? .negative : .positive
                            )
                            AccessibleFinancialRow(
                                title: "Stability Impact",
                                value: "\(consequence.outcome.resultingSnapshot.stabilityScore)/100 (\(stabilityDeltaText))"
                            )
                        }
                    }

                    InsightCard(
                        category: "Why This Happened",
                        title: consequence.outcome.narrativeResponse,
                        explanation: consequence.outcome.educationalLesson,
                        sentiment: consequence.outcome.netWorthChange.isNegative ? .neutral : .positive
                    )

                    PrimaryButton(consequence.nextActionTitle, systemImage: "arrow.right", action: onContinue)
                }
                .padding(24)
            }
            .moneyverseBackground(.results)
            .navigationTitle("Outcome")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
        }
    }

    private var cashSentiment: AccessibleFinancialRow.Sentiment {
        let diff = consequence.outcome.resultingSnapshot.cashBalance - consequence.outcome.previousSnapshot.cashBalance
        if diff.isNegative { return .negative }
        if diff.isPositive { return .positive }
        return .neutral
    }

    private var stabilityDeltaText: String {
        let delta = consequence.outcome.stabilityScoreChange
        if delta > 0 { return "+\(delta)" }
        return "\(delta)"
    }

    private var budgetTone: StatusBadge.Tone {
        switch consequence.budgetStatus {
        case .withinBudget: return .positive
        case .nearlyExhausted, .emergencyReserveDepleted: return .warning
        case .overallocated, .insufficientFunds: return .negative
        }
    }
}

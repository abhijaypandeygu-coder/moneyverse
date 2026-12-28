import SwiftUI

/// Detailed view for inspecting a single `FinancialGoal`, remaining target, and learning outcome.
public struct GoalDetailView: View {
    private let goal: FinancialGoal?
    private let onExploreWorld: (WorldIdentifier) -> Void

    public init(
        goal: FinancialGoal?,
        onExploreWorld: @escaping (WorldIdentifier) -> Void
    ) {
        self.goal = goal
        self.onExploreWorld = onExploreWorld
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                if let goal {
                    ElevatedCard {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                CategoryLabel(goal.category.rawValue)
                                Spacer()
                                if goal.isCompleted {
                                    SuccessBadge("Completed")
                                } else {
                                    StatusBadge("In Progress", tone: .warning)
                                }
                            }

                            Text(goal.title)
                                .moneyverseTypography(.screenHeading)
                                .foregroundStyle(SemanticColors.textPrimary)

                            Text(goal.description)
                                .moneyverseTypography(.bodyPrimary)
                                .foregroundStyle(SemanticColors.textSecondary)

                            LinearProgressBar(progress: goal.progressFraction, label: goal.title)

                            Text(remainingDescription(for: goal))
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textPrimary)
                        }
                    }

                    if let outcome = goal.learningOutcome {
                        InsightCard(
                            category: "Learning Outcome",
                            title: "Why This Matters",
                            explanation: outcome,
                            sentiment: .positive
                        )
                    }

                    if let world = goal.associatedWorld {
                        PrimaryButton("Explore \(world.title)", systemImage: world.systemImage) {
                            onExploreWorld(world)
                        }
                    }
                } else {
                    InformationCard(
                        title: "Goal Unavailable",
                        message: "This goal could not be found in your current simulation profile."
                    )
                }
            }
            .padding(24)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
        .moneyverseBackground(.dashboard)
        .navigationTitle("Goal Details")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private func remainingDescription(for goal: FinancialGoal) -> String {
        if goal.isCompleted {
            return "Objective achieved."
        }
        switch goal.unit {
        case .currency:
            return "Remaining: \(Money(minorUnits: goal.remainingValue).formatted())"
        case .count:
            return "Remaining: \(goal.remainingValue) to complete"
        }
    }
}

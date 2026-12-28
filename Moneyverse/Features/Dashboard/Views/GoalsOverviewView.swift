import SwiftUI

/// Dashboard goals preview with empty-state handling and navigation to all goals / details.
public struct GoalsOverviewView: View {
    private let goals: [FinancialGoal]
    private let completedMilestonesCount: Int
    private let totalMilestonesCount: Int
    private let onSelectGoal: (FinancialGoal) -> Void
    private let onViewAll: () -> Void

    public init(
        goals: [FinancialGoal],
        completedMilestonesCount: Int,
        totalMilestonesCount: Int,
        onSelectGoal: @escaping (FinancialGoal) -> Void,
        onViewAll: @escaping () -> Void
    ) {
        self.goals = goals
        self.completedMilestonesCount = completedMilestonesCount
        self.totalMilestonesCount = totalMilestonesCount
        self.onSelectGoal = onSelectGoal
        self.onViewAll = onViewAll
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader("Goals & Milestones", eyebrow: "\(completedMilestonesCount)/\(totalMilestonesCount) Milestones") {
                TertiaryButton("View All", systemImage: "chevron.right", action: onViewAll)
            }

            if goals.isEmpty {
                InformationCard(
                    title: "No Active Goals",
                    message: "Goals and milestones will appear here as you begin your simulation journey."
                )
            } else {
                ForEach(goals) { goal in
                    GoalProgressCard(goal: goal) {
                        onSelectGoal(goal)
                    }
                }
            }
        }
    }
}

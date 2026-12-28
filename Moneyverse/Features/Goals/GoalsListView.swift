import SwiftUI

/// Full list of categorized financial goals, learning objectives, and milestones.
public struct GoalsListView: View {
    private let goals: [FinancialGoal]
    private let milestones: [FinancialMilestone]
    private let onSelectGoal: (FinancialGoal) -> Void

    @State private var selectedCategory: GoalCategory? = nil

    public init(
        goals: [FinancialGoal],
        milestones: [FinancialMilestone],
        onSelectGoal: @escaping (FinancialGoal) -> Void
    ) {
        self.goals = goals
        self.milestones = milestones
        self.onSelectGoal = onSelectGoal
    }

    private var filteredGoals: [FinancialGoal] {
        guard let selectedCategory else { return goals }
        return goals.filter { $0.category == selectedCategory }
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        filterChip(title: "All", isSelected: selectedCategory == nil) {
                            selectedCategory = nil
                        }
                        ForEach(GoalCategory.allCases, id: \.self) { category in
                            filterChip(title: category.rawValue, isSelected: selectedCategory == category) {
                                selectedCategory = category
                            }
                        }
                    }
                }

                if filteredGoals.isEmpty {
                    InformationCard(
                        title: "No Goals in Category",
                        message: "Select another category or continue exploring worlds to track progress."
                    )
                } else {
                    ForEach(filteredGoals) { goal in
                        GoalProgressCard(goal: goal) {
                            onSelectGoal(goal)
                        }
                    }
                }
            }
            .padding(24)
            .frame(maxWidth: 820)
            .frame(maxWidth: .infinity)
        }
        .moneyverseBackground(.dashboard)
        .navigationTitle("Goals & Milestones")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private func filterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(FontStyles.navigationLabel)
                .foregroundStyle(isSelected ? SemanticColors.onGold : SemanticColors.textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? SemanticColors.accent : SemanticColors.surface)
                .overlay(
                    Capsule()
                        .stroke(isSelected ? SemanticColors.accent : SemanticColors.border, lineWidth: 1)
                )
                .clipShape(Capsule())
        }
        .buttonStyle(PressFeedbackButtonStyle())
    }
}

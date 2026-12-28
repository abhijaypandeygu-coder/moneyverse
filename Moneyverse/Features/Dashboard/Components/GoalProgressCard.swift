import SwiftUI

/// Interactive goal progress row/card showing current vs target and completion status.
public struct GoalProgressCard: View {
    private let goal: FinancialGoal
    private let action: () -> Void

    public init(goal: FinancialGoal, action: @escaping () -> Void) {
        self.goal = goal
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            StandardCard(padding: 16) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .center) {
                        CategoryLabel(goal.category.rawValue)
                        Spacer()
                        if goal.isCompleted {
                            SuccessBadge("Completed")
                        } else {
                            Text("\(Int((goal.progressFraction * 100).rounded()))%")
                                .moneyverseTypography(.percentage)
                                .foregroundStyle(SemanticColors.textSecondary)
                        }
                    }

                    Text(goal.title)
                        .moneyverseTypography(.cardTitle)
                        .foregroundStyle(SemanticColors.textPrimary)
                        .multilineTextAlignment(.leading)

                    LinearProgressBar(progress: goal.progressFraction, label: goal.title)

                    Text(formattedProgressText)
                        .moneyverseTypography(.caption)
                        .foregroundStyle(SemanticColors.textSecondary)
                }
            }
        }
        .buttonStyle(PressFeedbackButtonStyle())
        .accessibleCardElement(
            label: goal.title,
            value: formattedProgressText,
            hint: "Opens goal details.",
            isButton: true
        )
    }

    private var formattedProgressText: String {
        switch goal.unit {
        case .currency:
            let current = Money(minorUnits: goal.currentValue).formatted()
            let target = Money(minorUnits: goal.targetValue).formatted()
            return "\(current) of \(target)"
        case .count:
            return "\(goal.currentValue) of \(goal.targetValue) completed"
        }
    }
}

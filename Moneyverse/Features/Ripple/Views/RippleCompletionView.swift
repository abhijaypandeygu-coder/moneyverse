import SwiftUI

/// World 04 — RIPPLE completion summary.
public struct RippleCompletionView: View {
    private let branchCount: Int
    private let recordedDecisionCount: Int
    private let onExploreAgain: () -> Void
    private let onReturnToDashboard: () -> Void

    public init(
        branchCount: Int,
        recordedDecisionCount: Int,
        onExploreAgain: @escaping () -> Void,
        onReturnToDashboard: @escaping () -> Void
    ) {
        self.branchCount = branchCount
        self.recordedDecisionCount = recordedDecisionCount
        self.onExploreAgain = onExploreAgain
        self.onReturnToDashboard = onReturnToDashboard
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            SuccessBadge("RIPPLE Completed")

            Text("Every Choice Has a Cost.")
                .moneyverseTypography(.worldHeadline)
                .foregroundStyle(SemanticColors.textPrimary)

            ElevatedCard {
                VStack(alignment: .leading, spacing: 12) {
                    AccessibleFinancialRow(title: "Actual Decisions Recorded", value: "\(recordedDecisionCount)")
                    AccessibleFinancialRow(title: "Alternative Branches Explored", value: "\(branchCount)", sentiment: .positive)
                }
            }

            InsightCard(
                category: "MONEYVERSE Completed",
                title: "Four interconnected worlds",
                explanation: "You explored budgeting (SURVIVE), scam awareness (DETECT), compounding & inflation (GROW), and alternative timelines (RIPPLE).",
                sentiment: .positive
            )

            PrimaryButton("Return to Dashboard", systemImage: "house.fill", action: onReturnToDashboard)

            SecondaryButton("Explore More Branches", systemImage: "arrow.triangle.branch", action: onExploreAgain)
        }
    }
}

import SwiftUI

/// World 02 — DETECT completion summary screen.
public struct DetectCompletionView: View {
    private let awarenessScore: AwarenessScore?
    private let completedCount: Int
    private let onReviewInbox: () -> Void
    private let onReturnToDashboard: () -> Void

    public init(
        awarenessScore: AwarenessScore?,
        completedCount: Int,
        onReviewInbox: @escaping () -> Void,
        onReturnToDashboard: @escaping () -> Void
    ) {
        self.awarenessScore = awarenessScore
        self.completedCount = completedCount
        self.onReviewInbox = onReviewInbox
        self.onReturnToDashboard = onReturnToDashboard
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            SuccessBadge("DETECT Completed")

            Text("Investigation Complete")
                .moneyverseTypography(.worldHeadline)
                .foregroundStyle(SemanticColors.textPrimary)

            if let awarenessScore {
                ElevatedCard {
                    VStack(alignment: .leading, spacing: 12) {
                        AccessibleFinancialRow(
                            title: "Messages Investigated",
                            value: "\(completedCount)"
                        )
                        AccessibleFinancialRow(
                            title: "Average Awareness Score",
                            value: "\(awarenessScore.overall)/100 (\(awarenessScore.tier.rawValue))",
                            sentiment: .positive
                        )
                        AccessibleFinancialRow(
                            title: "Strongest Area",
                            value: awarenessScore.strongestArea
                        )
                    }
                }
            }

            InsightCard(
                category: "Fraud Awareness Principle",
                title: "Verify independently before acting",
                explanation: "Never trust urgency, unfamiliar links, or PIN requests to 'receive' money. Always verify through official channels.",
                sentiment: .positive
            )

            PrimaryButton("Return to Dashboard", systemImage: "house.fill", action: onReturnToDashboard)

            SecondaryButton("Review Inbox", systemImage: "tray.fill", action: onReviewInbox)
        }
    }
}

import SwiftUI

/// Summarizes overall educational Awareness Score dimensions across completed investigations.
public struct AwarenessDashboardView: View {
    private let score: AwarenessScore?
    private let completedCount: Int
    private let totalCount: Int
    private let onBackToInbox: () -> Void

    public init(
        score: AwarenessScore?,
        completedCount: Int,
        totalCount: Int,
        onBackToInbox: @escaping () -> Void
    ) {
        self.score = score
        self.completedCount = completedCount
        self.totalCount = totalCount
        self.onBackToInbox = onBackToInbox
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Awareness Breakdown", eyebrow: "\(completedCount) of \(totalCount) Completed")

            if let score {
                ElevatedCard {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            CircularProgressIndicator(
                                progress: Double(score.overall) / 100.0,
                                label: "Overall awareness score",
                                size: 68,
                                lineWidth: 7,
                                showsPercentage: false
                            )
                            .overlay {
                                Text("\(score.overall)")
                                    .moneyverseTypography(.currencyLineItem)
                                    .foregroundStyle(SemanticColors.textPrimary)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                StatusBadge(score.tier.rawValue, tone: .positive)
                                Text("Educational in-app score, not a certified cybersecurity assessment.")
                                    .moneyverseTypography(.caption)
                                    .foregroundStyle(SemanticColors.textSecondary)
                            }
                        }

                        Divider().overlay(SemanticColors.divider)

                        AccessibleFinancialRow(title: "Strongest Area", value: score.strongestArea, sentiment: .positive)
                        AccessibleFinancialRow(title: "Focus Area", value: score.improvementArea, sentiment: .neutral)
                    }
                }
            } else {
                InformationCard(
                    title: "No Completed Investigations Yet",
                    message: "Complete at least one message investigation to view your awareness score breakdown."
                )
            }

            SecondaryButton("Back to Inbox", systemImage: "chevron.left", action: onBackToInbox)
        }
    }
}

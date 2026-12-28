import SwiftUI

/// Side-by-side comparison clearly labeling Actual Path vs Alternative (Hypothetical) Outcome.
public struct FutureComparisonView: View {
    private let comparison: FutureComparison?
    private let onContinue: () -> Void

    public init(comparison: FutureComparison?, onContinue: @escaping () -> Void) {
        self.comparison = comparison
        self.onContinue = onContinue
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Future Comparison", eyebrow: "Like-for-Like Checkpoint")

            if let comparison {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: 12) {
                        outcomeCard(comparison.primaryOutcome, badgeTitle: "ACTUAL PATH", tone: .warning)
                        outcomeCard(comparison.alternativeOutcome, badgeTitle: "HYPOTHETICAL", tone: .positive)
                    }
                    VStack(spacing: 12) {
                        outcomeCard(comparison.primaryOutcome, badgeTitle: "ACTUAL PATH", tone: .warning)
                        outcomeCard(comparison.alternativeOutcome, badgeTitle: "HYPOTHETICAL", tone: .positive)
                    }
                }

                StandardCard {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader("Key Differences", eyebrow: comparison.causeDecisionTitle)

                        ForEach(comparison.keyDifferences, id: \.self) { diff in
                            HStack(spacing: 8) {
                                Image(systemName: "arrow.triangle.branch")
                                    .foregroundStyle(SemanticColors.accent)
                                    .accessibilityHidden(true)
                                Text(diff)
                                    .moneyverseTypography(.bodySecondary)
                                    .foregroundStyle(SemanticColors.textPrimary)
                            }
                        }
                    }
                }
            } else {
                InformationCard(
                    title: "No Branch Selected",
                    message: "Create or select an alternative branch from the Timeline to compare actual and hypothetical futures."
                )
            }

            PrimaryButton("Open Deterministic Replay", systemImage: "play.circle.fill", action: onContinue)
        }
    }

    private func outcomeCard(
        _ outcome: FinancialOutcomeSnapshot,
        badgeTitle: String,
        tone: StatusBadge.Tone
    ) -> some View {
        ElevatedCard(padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                StatusBadge(badgeTitle, tone: tone)

                Text(outcome.label)
                    .moneyverseTypography(.cardTitle)
                    .foregroundStyle(SemanticColors.textPrimary)

                AccessibleFinancialRow(title: "Cash", value: outcome.cash.formatted())
                AccessibleFinancialRow(title: "Savings", value: outcome.savings.formatted())
                AccessibleFinancialRow(title: "Debt", value: outcome.debt.formatted())
                Divider().overlay(SemanticColors.divider)
                AccessibleFinancialRow(title: "Net Worth", value: outcome.netWorth.formatted())
                AccessibleFinancialRow(
                    title: "Stability",
                    value: "\(outcome.stabilityScore)/100 (\(outcome.stabilityCategory.rawValue))"
                )
            }
        }
    }
}

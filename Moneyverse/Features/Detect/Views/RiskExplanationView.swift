import SwiftUI

/// Progressive-disclosure Risk Explanation and Awareness Score breakdown after an investigation.
public struct RiskExplanationView: View {
    private let result: InvestigationResult
    private let onDone: () -> Void

    public init(result: InvestigationResult, onDone: @escaping () -> Void) {
        self.result = result
        self.onDone = onDone
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            if result.isSafeResponse {
                SuccessBadge(result.riskExplanation.resultHeadline)
            } else {
                RiskBadge(result.riskExplanation.resultHeadline)
            }

            ElevatedCard {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        CategoryLabel("Awareness Score", systemImage: "shield.checkered")
                        Spacer()
                        Text("\(result.awarenessScore.overall)/100")
                            .moneyverseTypography(.currencyBalance)
                            .foregroundStyle(SemanticColors.textPrimary)
                    }

                    Text("\(result.awarenessScore.tier.rawValue) • In-app educational score")
                        .moneyverseTypography(.caption)
                        .foregroundStyle(SemanticColors.textSecondary)

                    Divider().overlay(SemanticColors.divider)

                    AccessibleFinancialRow(
                        title: "Detection Accuracy",
                        value: "\(result.awarenessScore.detectionAccuracy)/35"
                    )
                    AccessibleFinancialRow(
                        title: "Evidence Investigation",
                        value: "\(result.awarenessScore.evidenceSelection)/25"
                    )
                    AccessibleFinancialRow(
                        title: "Decision Quality",
                        value: "\(result.awarenessScore.decisionQuality)/30"
                    )
                    AccessibleFinancialRow(
                        title: "Learning Feedback",
                        value: "\(result.awarenessScore.learningFeedback)/10"
                    )
                }
            }

            if let outcome = result.financialOutcome, outcome.netWorthChange.isNegative {
                InsightCard(
                    category: "Fictional Financial Impact",
                    title: "Simulated Loss: \(outcome.netWorthChange.formatted())",
                    explanation: outcome.educationalLesson,
                    sentiment: .risk
                )
            }

            StandardCard {
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader("Warning Signs", eyebrow: result.riskExplanation.evidenceSummary)
                    ForEach(result.riskExplanation.warningSigns, id: \.self) { sign in
                        bulletRow(icon: "exclamationmark.triangle.fill", tint: SemanticColors.warning, text: sign)
                    }
                }
            }

            StandardCard {
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader("Potential Consequences")
                    ForEach(result.riskExplanation.potentialConsequences, id: \.self) { item in
                        bulletRow(icon: "shield.slash.fill", tint: SemanticColors.negative, text: item)
                    }
                }
            }

            StandardCard {
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader("Safe Next Steps")
                    ForEach(result.riskExplanation.safeNextSteps, id: \.self) { step in
                        bulletRow(icon: "checkmark.circle.fill", tint: SemanticColors.positive, text: step)
                    }
                }
            }

            InsightCard(
                category: "Key Takeaway",
                title: "What to Remember",
                explanation: result.riskExplanation.keyTakeaway,
                sentiment: .positive
            )

            PrimaryButton("Return to Inbox", systemImage: "tray.fill", action: onDone)
        }
    }

    private func bulletRow(icon: String, tint: Color, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.caption.weight(.semibold))
                .foregroundStyle(tint)
                .accessibilityHidden(true)
            Text(text)
                .moneyverseTypography(.bodySecondary)
                .foregroundStyle(SemanticColors.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

import SwiftUI

/// Structured educational reflection summarizing trade-offs and key takeaways.
public struct ReflectionView: View {
    private let reflection: ReflectionSummary?
    private let onComplete: () -> Void

    public init(reflection: ReflectionSummary?, onComplete: @escaping () -> Void) {
        self.reflection = reflection
        self.onComplete = onComplete
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Reflection & Trade-Offs", eyebrow: "What You Discovered")

            if let reflection {
                InsightCard(
                    category: "Outcome Difference",
                    title: reflection.keyDecisionTitle,
                    explanation: reflection.primaryDifferenceHeadline,
                    sentiment: .positive
                )

                ForEach(reflection.tradeOffs) { tradeOff in
                    StandardCard(padding: 16) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(tradeOff.optionTitle)
                                .moneyverseTypography(.cardTitle)
                                .foregroundStyle(SemanticColors.textPrimary)
                            Text("Benefit: \(tradeOff.benefit)")
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.positive)
                            Text("Trade-off: \(tradeOff.cost)")
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textSecondary)
                        }
                    }
                }

                StandardCard {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader("Optional Reflection Questions")
                        ForEach(reflection.reflectionQuestions, id: \.self) { question in
                            Text("• \(question)")
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textPrimary)
                        }
                    }
                }

                InsightCard(
                    category: "Key Takeaway",
                    title: "The Ripple Principle",
                    explanation: reflection.keyTakeaway,
                    sentiment: .neutral
                )
            } else {
                InformationCard(
                    title: "No Comparison Yet",
                    message: "Create an alternative branch to generate a personalized trade-off reflection."
                )
            }

            PrimaryButton("Complete RIPPLE World", systemImage: "checkmark.circle.fill", action: onComplete)
        }
    }
}

import SwiftUI

/// Dedicated Insights screen showing only real simulation-derived observations.
public struct InsightsView: View {
    private let insights: [FinancialInsight]
    private let stability: FinancialStability

    public init(insights: [FinancialInsight], stability: FinancialStability) {
        self.insights = insights
        self.stability = stability
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                if insights.isEmpty {
                    InformationCard(
                        title: "No Simulation Insights Yet",
                        message: "Insights are generated from your actual decisions, savings habits, and scam-detection outcomes. Complete your first scenario to see tailored observations here.",
                        systemImage: "lightbulb.fill",
                        badgeText: "Awaiting Data"
                    )
                } else {
                    ForEach(insights) { insight in
                        InsightCard(
                            category: insight.category,
                            title: insight.title,
                            explanation: insight.explanation,
                            sentiment: mapSentiment(insight.sentiment)
                        )
                    }
                }

                SectionHeader("Current Stability Drivers", eyebrow: "Live Evaluation")

                ForEach(stability.positiveFactors + stability.negativeFactors) { factor in
                    StandardCard(padding: 14) {
                        VStack(alignment: .leading, spacing: 6) {
                            StatusBadge(
                                factor.title,
                                tone: factor.impact == .positive ? .positive : .negative
                            )
                            Text(factor.detail)
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textSecondary)
                        }
                    }
                }
            }
            .padding(24)
            .frame(maxWidth: 820)
            .frame(maxWidth: .infinity)
        }
        .moneyverseBackground(.dashboard)
        .navigationTitle("Financial Insights")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private func mapSentiment(_ sentiment: FinancialInsight.Sentiment) -> InsightCard.Sentiment {
        switch sentiment {
        case .neutral: return .neutral
        case .positive: return .positive
        case .risk: return .risk
        }
    }
}

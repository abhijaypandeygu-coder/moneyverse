import SwiftUI

/// Insights preview section strictly grounded in real simulation data (no fabricated insights).
public struct InsightsEntryView: View {
    private let insights: [FinancialInsight]
    private let onOpenInsights: () -> Void

    public init(insights: [FinancialInsight], onOpenInsights: @escaping () -> Void) {
        self.insights = insights
        self.onOpenInsights = onOpenInsights
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader("Financial Insights", eyebrow: "Simulation Observations") {
                TertiaryButton("Open", systemImage: "chevron.right", action: onOpenInsights)
            }

            if insights.isEmpty {
                InformationCard(
                    title: "No Insights Recorded Yet",
                    message: "Complete your first scenario or decision to unlock personalized observations based on your choices.",
                    badgeText: "Initial State"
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
        }
    }

    private func mapSentiment(_ sentiment: FinancialInsight.Sentiment) -> InsightCard.Sentiment {
        switch sentiment {
        case .neutral: return .neutral
        case .positive: return .positive
        case .risk: return .risk
        }
    }
}

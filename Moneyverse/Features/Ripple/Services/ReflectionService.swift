import Foundation

/// Builds structured educational `ReflectionSummary` insights grounded in real comparison diffs.
public struct ReflectionService: Sendable {
    public init() {}

    public func buildReflection(
        decisionTitle: String,
        originalActionTitle: String,
        alternativeActionTitle: String,
        comparison: FutureComparison
    ) -> ReflectionSummary {
        let netDiff = comparison.netWorthDifference
        let stabDiff = comparison.stabilityDifference

        let headline: String
        if netDiff.isPositive {
            headline = "Alternative path improves net worth by \(netDiff.formatted(showSign: true))."
        } else if netDiff.isNegative {
            headline = "Alternative path reduces net worth by \(netDiff.formatted(showSign: true))."
        } else if stabDiff > 0 {
            headline = "Same net worth, but stability improves by +\(stabDiff) pts."
        } else {
            headline = "Both choices produce similar short-term balances with different flexibility."
        }

        let tradeOffs = [
            DecisionTradeOff(
                id: "tradeoff.original",
                optionTitle: originalActionTitle,
                benefit: "Reflected your recorded choice and immediate priority.",
                cost: "Shaped your actual cash, savings, and stability trajectory."
            ),
            DecisionTradeOff(
                id: "tradeoff.alternative",
                optionTitle: alternativeActionTitle,
                benefit: netDiff.isPositive || stabDiff > 0
                    ? "Stronger hypothetical resilience (\(comparison.keyDifferences.joined(separator: ", ")))."
                    : "Alternative allocation of resources.",
                cost: "Requires choosing a different immediate trade-off."
            )
        ]

        return ReflectionSummary(
            keyDecisionTitle: decisionTitle,
            originalActionTitle: originalActionTitle,
            alternativeActionTitle: alternativeActionTitle,
            primaryDifferenceHeadline: headline,
            tradeOffs: tradeOffs,
            keyTakeaway: "Every financial decision creates a ripple. Small changes in spending, saving, or verification reshape future flexibility.",
            reflectionQuestions: [
                "Which consequence surprised you most?",
                "What would you choose differently if you started again?",
                "How did this decision affect your emergency resilience?"
            ]
        )
    }
}

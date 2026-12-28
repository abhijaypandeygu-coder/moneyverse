import Foundation

/// Normalized outcome snapshot for like-for-like timeline comparisons.
public struct FinancialOutcomeSnapshot: Equatable, Sendable {
    public let label: String
    public let isHypothetical: Bool
    public let cash: Money
    public let savings: Money
    public let debt: Money
    public let totalAssets: Money
    public let netWorth: Money
    public let stabilityScore: Int
    public let stabilityCategory: StabilityCategory
    public let checkpointSequence: Int

    public init(
        label: String,
        isHypothetical: Bool,
        snapshot: FinancialStateSnapshot,
        checkpointSequence: Int,
        thresholds: StabilityThresholds = .default
    ) {
        self.label = label
        self.isHypothetical = isHypothetical
        self.cash = snapshot.cashBalance
        self.savings = snapshot.savingsBalance
        self.debt = snapshot.debtBalance
        self.totalAssets = snapshot.totalAssets
        self.netWorth = snapshot.netWorth
        self.stabilityScore = snapshot.stabilityScore
        self.stabilityCategory = thresholds.category(for: snapshot.stabilityScore)
        self.checkpointSequence = checkpointSequence
    }
}

/// Like-for-like comparison between actual and alternative outcomes.
public struct FutureComparison: Equatable, Sendable {
    public let primaryLabel: String
    public let alternativeLabel: String
    public let primaryOutcome: FinancialOutcomeSnapshot
    public let alternativeOutcome: FinancialOutcomeSnapshot
    public let cashDifference: Money
    public let savingsDifference: Money
    public let debtDifference: Money
    public let netWorthDifference: Money
    public let stabilityDifference: Int
    public let causeDecisionTitle: String
    public let keyDifferences: [String]
}

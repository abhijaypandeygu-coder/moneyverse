import Foundation

public struct DecisionTradeOff: Identifiable, Equatable, Sendable {
    public let id: String
    public let optionTitle: String
    public let benefit: String
    public let cost: String
}

/// Structured reflection summary translating timeline comparisons into clear learning.
public struct ReflectionSummary: Equatable, Sendable {
    public let keyDecisionTitle: String
    public let originalActionTitle: String
    public let alternativeActionTitle: String
    public let primaryDifferenceHeadline: String
    public let tradeOffs: [DecisionTradeOff]
    public let keyTakeaway: String
    public let reflectionQuestions: [String]
}

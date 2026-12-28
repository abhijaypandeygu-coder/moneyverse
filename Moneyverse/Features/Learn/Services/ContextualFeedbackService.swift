import Foundation

/// Generates accurate, supportive `ContextualFeedback` from real Module 4 `DecisionHistoryEntry` records.
public struct ContextualFeedbackService: Sendable {
    public init() {}

    public func feedback(for entry: DecisionHistoryEntry) -> ContextualFeedback {
        let isPositive = entry.netWorthChange.minorUnits >= 0 && entry.stabilityScoreChange >= 0
        let category: FeedbackCategory
        let headline: String
        let conceptIDs: [String]
        let lessonID: String?

        switch entry.world {
        case .survive:
            category = isPositive ? .goodUnderConstraints : .riskyDecision
            headline = isPositive ? "Resilient Budget Decision" : "Tighter Monthly Liquidity"
            conceptIDs = ["concept.needs_vs_wants", "concept.opportunity_cost"]
            lessonID = isPositive ? "lesson.emergency_fund" : "lesson.needs_vs_wants"
        case .detect:
            category = isPositive ? .positive : .missedEvidence
            headline = isPositive ? "Safe Investigation Response" : "Simulated Fraud Exposure"
            conceptIDs = ["concept.phishing", "concept.impersonation"]
            lessonID = entry.decisionID.contains("upi") ? "lesson.upi_safety" : "lesson.phishing_indicators"
        case .grow:
            category = .positive
            headline = "Future-Focused Allocation"
            conceptIDs = ["concept.compound_interest", "concept.inflation"]
            lessonID = "lesson.compound_interest"
        case .ripple:
            category = .positive
            headline = "Consequence Explored"
            conceptIDs = ["concept.opportunity_cost", "concept.net_worth"]
            lessonID = "lesson.delayed_consequences"
        }

        let tradeOff = "Net worth changed by \(entry.netWorthChange.formatted(showSign: true)); stability changed by \(entry.stabilityScoreChange >= 0 ? "+\(entry.stabilityScoreChange)" : "\(entry.stabilityScoreChange)")."

        return ContextualFeedback(
            id: "fb.\(entry.executionID.uuidString)",
            sourceDecisionID: entry.decisionID,
            category: category,
            headline: headline,
            explanation: entry.outcomeNarrative,
            tradeOffNote: tradeOff,
            keyTakeaway: entry.educationalLesson,
            relatedConceptIDs: conceptIDs,
            recommendedLessonID: lessonID
        )
    }
}

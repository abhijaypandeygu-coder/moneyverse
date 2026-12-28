import Foundation

public enum FeedbackCategory: String, Codable, Equatable, Sendable {
    case positive = "Sound Choice"
    case riskyDecision = "Risky Choice"
    case goodUnderConstraints = "Smart Trade-Off"
    case missedEvidence = "Review Evidence"
    case uncertainSituation = "Verify First"
}

/// Accurate, supportive feedback derived from an actual recorded `DecisionHistoryEntry`.
public struct ContextualFeedback: Identifiable, Equatable, Sendable {
    public let id: String
    public let sourceDecisionID: String
    public let category: FeedbackCategory
    public let headline: String
    public let explanation: String
    public let tradeOffNote: String
    public let keyTakeaway: String
    public let relatedConceptIDs: [String]
    public let recommendedLessonID: String?
}

public struct ScamEducationEntry: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let scamType: String
    public let warningSigns: [String]
    public let manipulationTactic: String
    public let potentialConsequence: String
    public let safeResponse: String
}

public struct LearningRecommendation: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let lessonID: String
    public let title: String
    public let reason: String
    public let supportingDecisionIDs: [String]
    public let priority: Int
    public var isDismissed: Bool

    public init(
        id: String,
        lessonID: String,
        title: String,
        reason: String,
        supportingDecisionIDs: [String] = [],
        priority: Int = 1,
        isDismissed: Bool = false
    ) {
        self.id = id
        self.lessonID = lessonID
        self.title = title
        self.reason = reason
        self.supportingDecisionIDs = supportingDecisionIDs
        self.priority = priority
        self.isDismissed = isDismissed
    }
}

public struct DecisionPattern: Identifiable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let explanation: String
    public let observedCount: Int
    public let isPositive: Bool
    public let supportingDecisionIDs: [String]
}

public struct PersonalizedReflectionSummary: Equatable, Sendable {
    public let totalDecisionsAnalysed: Int
    public let hasSufficientData: Bool
    public let strongestArea: String?
    public let mostFrequentWorld: WorldIdentifier?
    public let patterns: [DecisionPattern]
    public let primaryLearningOpportunity: String
    public let recommendedLessonID: String?
    public let practicalTakeaway: String
}

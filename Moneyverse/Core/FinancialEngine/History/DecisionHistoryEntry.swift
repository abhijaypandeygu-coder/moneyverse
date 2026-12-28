import Foundation

/// Immutable chronological record of a successfully executed decision with before-and-after snapshots.
/// Designed as the foundation for Module 8 (Ripple Effect timeline reconstruction).
public struct DecisionHistoryEntry: Identifiable, Codable, Equatable, Sendable {
    public let executionID: UUID
    public let decisionID: String
    public let optionID: String
    public let scenarioID: String
    public let world: WorldIdentifier
    public let category: DecisionCategory
    public let decisionTitle: String
    public let selectedOptionTitle: String
    public let beforeSnapshot: FinancialStateSnapshot
    public let afterSnapshot: FinancialStateSnapshot
    public let appliedEffects: [DecisionEffect]
    public let outcomeNarrative: String
    public let educationalLesson: String
    public let eventID: String?
    public let timestamp: Date
    public let status: DecisionExecutionStatus

    public var id: UUID { executionID }

    public var netWorthChange: Money {
        afterSnapshot.netWorth - beforeSnapshot.netWorth
    }

    public var stabilityScoreChange: Int {
        afterSnapshot.stabilityScore - beforeSnapshot.stabilityScore
    }
}

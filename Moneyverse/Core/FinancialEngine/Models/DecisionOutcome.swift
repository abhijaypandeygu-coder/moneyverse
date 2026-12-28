import Foundation

public enum DecisionExecutionStatus: String, Codable, Equatable, Sendable {
    case succeeded
    case rejected
}

/// Request submitted to `DecisionEngine` to apply a user's selected option.
public struct DecisionExecutionRequest: Equatable, Sendable {
    public let executionID: UUID
    public let decisionID: String
    public let optionID: String
    public let eventID: String?
    public let timestamp: Date

    public init(
        executionID: UUID = UUID(),
        decisionID: String,
        optionID: String,
        eventID: String? = nil,
        timestamp: Date = Date()
    ) {
        self.executionID = executionID
        self.decisionID = decisionID
        self.optionID = optionID
        self.eventID = eventID
        self.timestamp = timestamp
    }
}

/// Complete traceable outcome returned after executing a decision.
public struct DecisionOutcome: Equatable, Sendable {
    public let executionID: UUID
    public let decisionID: String
    public let optionID: String
    public let previousSnapshot: FinancialStateSnapshot
    public let resultingSnapshot: FinancialStateSnapshot
    public let appliedEffects: [DecisionEffect]
    public let netWorthChange: Money
    public let stabilityScoreChange: Int
    public let narrativeResponse: String
    public let educationalLesson: String
    public let timestamp: Date
    public let status: DecisionExecutionStatus
}

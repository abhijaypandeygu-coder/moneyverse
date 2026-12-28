import Foundation

public enum TimelineType: String, Codable, Equatable, Sendable {
    case original = "Actual Path"
    case alternative = "Alternative Path"
}

/// Restorable, immutable point-in-time checkpoint on a timeline.
public struct DecisionCheckpoint: Identifiable, Codable, Equatable, Sendable {
    public let checkpointID: String
    public let timelineID: String
    public let sourceDecisionID: String?
    public let label: String
    public let snapshot: FinancialStateSnapshot
    public let sequencePosition: Int

    public var id: String { checkpointID }

    public init(
        checkpointID: String,
        timelineID: String,
        sourceDecisionID: String?,
        label: String,
        snapshot: FinancialStateSnapshot,
        sequencePosition: Int
    ) {
        self.checkpointID = checkpointID
        self.timelineID = timelineID
        self.sourceDecisionID = sourceDecisionID
        self.label = label
        self.snapshot = snapshot
        self.sequencePosition = sequencePosition
    }
}

public enum OutcomeMarker: String, Codable, Equatable, Sendable {
    case positive = "Positive Outcome"
    case negative = "Negative Outcome"
    case neutral = "Neutral"
    case delayed = "Delayed Effect"
    case hypothetical = "Hypothetical"
}

/// Chronological event on a timeline built directly from Module 4 `DecisionHistoryEntry`.
public struct TimelineEvent: Identifiable, Codable, Equatable, Sendable {
    public let eventID: String
    public let decisionID: String
    public let optionID: String
    public let scenarioID: String
    public let world: WorldIdentifier
    public let category: DecisionCategory
    public let title: String
    public let selectedActionTitle: String
    public let sequencePosition: Int
    public let timestamp: Date
    public let beforeSnapshot: FinancialStateSnapshot
    public let afterSnapshot: FinancialStateSnapshot
    public let appliedEffects: [DecisionEffect]
    public let outcomeMarker: OutcomeMarker
    public let preCheckpointID: String
    public let postCheckpointID: String

    public var id: String { eventID }

    public var netWorthChange: Money {
        afterSnapshot.netWorth - beforeSnapshot.netWorth
    }

    public var stabilityChange: Int {
        afterSnapshot.stabilityScore - beforeSnapshot.stabilityScore
    }
}

/// Immutable timeline container representing either the actual journey or an alternative branch.
public struct RippleTimeline: Identifiable, Codable, Equatable, Sendable {
    public let timelineID: String
    public let name: String
    public let type: TimelineType
    public let parentTimelineID: String?
    public let events: [TimelineEvent]
    public let checkpoints: [DecisionCheckpoint]

    public var id: String { timelineID }

    public var finalSnapshot: FinancialStateSnapshot? {
        events.last?.afterSnapshot ?? checkpoints.last?.snapshot
    }
}

import Foundation

public enum BranchStatus: String, Codable, Equatable, Sendable {
    case active = "Active Branch"
    case archived = "Archived"
}

/// Independent hypothetical branch created from a pre-decision checkpoint.
///
/// Never modifies the parent or original timeline.
public struct TimelineBranch: Identifiable, Codable, Equatable, Sendable {
    public let branchID: UUID
    public var name: String
    public let parentTimelineID: String
    public let branchingDecisionID: String
    public let startingCheckpointID: String
    public let alternativeActionTitle: String
    public let alternativeEffects: [DecisionEffect]
    public let createdAt: Date
    public let startingSnapshot: FinancialStateSnapshot
    public let resultingSnapshot: FinancialStateSnapshot
    public let consequences: [RippleConsequence]
    public var status: BranchStatus

    public var id: UUID { branchID }

    public var netWorthDeltaFromStart: Money {
        resultingSnapshot.netWorth - startingSnapshot.netWorth
    }

    public var stabilityDeltaFromStart: Int {
        resultingSnapshot.stabilityScore - startingSnapshot.stabilityScore
    }
}

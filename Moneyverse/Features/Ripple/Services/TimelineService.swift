import Foundation

/// Builds the immutable original `RippleTimeline` and checkpoints from Module 4 `DecisionHistoryStore`.
public struct TimelineService: Sendable {
    public static let originalTimelineID = "timeline.original"

    public init() {}

    public func buildOriginalTimeline(
        from entries: [DecisionHistoryEntry],
        initialState: FinancialState,
        initialStabilityScore: Int
    ) -> RippleTimeline {
        let chronological = entries.sorted { $0.timestamp < $1.timestamp }
        var checkpoints: [DecisionCheckpoint] = []
        var events: [TimelineEvent] = []

        let startSnapshot = chronological.first?.beforeSnapshot ?? FinancialStateSnapshot(
            state: initialState,
            stabilityScore: initialStabilityScore,
            timestamp: initialState.updatedAt
        )
        checkpoints.append(
            DecisionCheckpoint(
                checkpointID: "cp.original.0",
                timelineID: Self.originalTimelineID,
                sourceDecisionID: nil,
                label: "Initial Financial State",
                snapshot: startSnapshot,
                sequencePosition: 0
            )
        )

        for (index, entry) in chronological.enumerated() {
            let seq = index + 1
            let preID = "cp.original.pre.\(seq)"
            let postID = "cp.original.post.\(seq)"

            checkpoints.append(
                DecisionCheckpoint(
                    checkpointID: preID,
                    timelineID: Self.originalTimelineID,
                    sourceDecisionID: entry.decisionID,
                    label: "Before: \(entry.decisionTitle)",
                    snapshot: entry.beforeSnapshot,
                    sequencePosition: seq
                )
            )
            checkpoints.append(
                DecisionCheckpoint(
                    checkpointID: postID,
                    timelineID: Self.originalTimelineID,
                    sourceDecisionID: entry.decisionID,
                    label: "After: \(entry.selectedOptionTitle)",
                    snapshot: entry.afterSnapshot,
                    sequencePosition: seq
                )
            )

            let marker: OutcomeMarker
            let netDiff = entry.netWorthChange
            if netDiff.isPositive || entry.stabilityScoreChange > 0 {
                marker = .positive
            } else if netDiff.isNegative || entry.stabilityScoreChange < 0 {
                marker = .negative
            } else {
                marker = .neutral
            }

            events.append(
                TimelineEvent(
                    eventID: entry.executionID.uuidString,
                    decisionID: entry.decisionID,
                    optionID: entry.optionID,
                    scenarioID: entry.scenarioID,
                    world: entry.world,
                    category: entry.category,
                    title: entry.decisionTitle,
                    selectedActionTitle: entry.selectedOptionTitle,
                    sequencePosition: seq,
                    timestamp: entry.timestamp,
                    beforeSnapshot: entry.beforeSnapshot,
                    afterSnapshot: entry.afterSnapshot,
                    appliedEffects: entry.appliedEffects,
                    outcomeMarker: marker,
                    preCheckpointID: preID,
                    postCheckpointID: postID
                )
            )
        }

        return RippleTimeline(
            timelineID: Self.originalTimelineID,
            name: "Original Future",
            type: .original,
            parentTimelineID: nil,
            events: events,
            checkpoints: checkpoints
        )
    }
}

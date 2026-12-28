import Foundation

/// Deterministic replay controller operating in isolation from authoritative state.
public struct ReplayService: Sendable {
    public init() {}

    public func makeSession(for timeline: RippleTimeline, mode: ReplayMode = .viewReplay) -> ReplaySession {
        ReplaySession(
            sourceTimelineID: timeline.timelineID,
            startingCheckpointID: timeline.checkpoints.first?.checkpointID,
            mode: mode,
            currentPosition: 0,
            totalSteps: timeline.events.count,
            status: .idle
        )
    }

    public func stepForward(_ session: ReplaySession) -> ReplaySession {
        var next = session
        guard next.totalSteps > 0 else { return next }
        if next.currentPosition + 1 < next.totalSteps {
            next.currentPosition += 1
            next.status = .paused
        } else {
            next.status = .completed
        }
        return next
    }

    public func stepBackward(_ session: ReplaySession) -> ReplaySession {
        var next = session
        if next.currentPosition > 0 {
            next.currentPosition -= 1
            next.status = .paused
        }
        return next
    }

    public func restart(_ session: ReplaySession) -> ReplaySession {
        var next = session
        next.currentPosition = 0
        next.status = .idle
        return next
    }
}

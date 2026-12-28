import Foundation

public enum ReplayMode: String, Codable, Equatable, CaseIterable, Identifiable, Sendable {
    case viewReplay = "View Replay"
    case replayScenario = "Replay Scenario"
    case exploreAlternative = "Explore Alternative"
    case restoreCheckpoint = "Restore Checkpoint"

    public var id: String { rawValue }
}

public enum ReplayStatus: String, Codable, Equatable, Sendable {
    case idle = "Ready"
    case playing = "Playing"
    case paused = "Paused"
    case completed = "Completed"
}

/// Isolated replay state that never mutates the authoritative `FinancialSimulationStore`.
public struct ReplaySession: Identifiable, Equatable, Sendable {
    public let replayID: UUID
    public let sourceTimelineID: String
    public let startingCheckpointID: String?
    public let mode: ReplayMode
    public var currentPosition: Int
    public let totalSteps: Int
    public var status: ReplayStatus

    public var id: UUID { replayID }

    public init(
        replayID: UUID = UUID(),
        sourceTimelineID: String,
        startingCheckpointID: String? = nil,
        mode: ReplayMode = .viewReplay,
        currentPosition: Int = 0,
        totalSteps: Int,
        status: ReplayStatus = .idle
    ) {
        self.replayID = replayID
        self.sourceTimelineID = sourceTimelineID
        self.startingCheckpointID = startingCheckpointID
        self.mode = mode
        self.totalSteps = max(0, totalSteps)
        self.currentPosition = min(max(0, currentPosition), max(0, totalSteps - 1))
        self.status = status
    }
}

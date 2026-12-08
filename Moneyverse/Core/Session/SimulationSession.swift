import Foundation

/// High-level stage within a MONEYVERSE simulation session.
/// Designed as a clean integration point for future world modules.
public enum SimulationStage: String, Codable, Equatable, Sendable {
    case dashboard
    case worldSurvive
    case worldDetect
    case worldGrow
    case worldRipple
    case completed
}

/// Represents a single deterministic simulation session.
///
/// Intentionally minimal for Module 1; future modules will attach world-specific
/// scenario states and financial timelines via `sessionID`.
public struct SimulationSession: Identifiable, Codable, Equatable, Sendable {
    public let sessionID: UUID
    public let startedAt: Date
    public var currentStage: SimulationStage
    public var isActive: Bool
    public var lastUpdatedAt: Date

    public var id: UUID { sessionID }

    public init(
        sessionID: UUID = UUID(),
        startedAt: Date = Date(),
        currentStage: SimulationStage = .dashboard,
        isActive: Bool = true,
        lastUpdatedAt: Date? = nil
    ) {
        self.sessionID = sessionID
        self.startedAt = startedAt
        self.currentStage = currentStage
        self.isActive = isActive
        self.lastUpdatedAt = lastUpdatedAt ?? startedAt
    }
}

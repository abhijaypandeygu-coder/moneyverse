import Foundation
import Observation

/// Manages the lifecycle of the active `SimulationSession` independently from SwiftUI views.
@MainActor
@Observable
public final class SessionManager {
    public private(set) var currentSession: SimulationSession?
    public private(set) var status: SessionStatus = .notStarted

    private let dateProvider: () -> Date

    public init(dateProvider: @escaping () -> Date = Date.init) {
        self.dateProvider = dateProvider
    }

    public var hasActiveSession: Bool {
        status == .active && currentSession?.isActive == true
    }

    /// Starts a new simulation session if none is currently active.
    ///
    /// Prevents accidental duplicate sessions by returning the existing active session
    /// when a session is already in progress.
    @discardableResult
    public func startSession() -> SimulationSession {
        if let existing = currentSession, status == .active, existing.isActive {
            return existing
        }

        let now = dateProvider()
        let session = SimulationSession(
            sessionID: UUID(),
            startedAt: now,
            currentStage: .dashboard,
            isActive: true,
            lastUpdatedAt: now
        )
        currentSession = session
        status = .active
        return session
    }

    /// Ends any existing session and starts a fresh simulation session with a new identifier.
    @discardableResult
    public func restartSession() -> SimulationSession {
        let now = dateProvider()
        let freshSession = SimulationSession(
            sessionID: UUID(),
            startedAt: now,
            currentStage: .dashboard,
            isActive: true,
            lastUpdatedAt: now
        )
        currentSession = freshSession
        status = .active
        return freshSession
    }

    /// Clears the current simulation session without altering onboarding or unrelated preferences.
    public func resetSession() {
        currentSession = nil
        status = .notStarted
    }

    /// Updates the current stage of an active session.
    /// Returns `false` if no active session exists.
    @discardableResult
    public func updateStage(_ stage: SimulationStage) -> Bool {
        guard var session = currentSession, status == .active, session.isActive else {
            return false
        }

        session.currentStage = stage
        session.lastUpdatedAt = dateProvider()
        currentSession = session
        return true
    }

    /// Marks the active simulation session as completed.
    /// Returns `false` if no active session exists.
    @discardableResult
    public func completeSession() -> Bool {
        guard var session = currentSession, status == .active, session.isActive else {
            return false
        }

        session.currentStage = .completed
        session.isActive = false
        session.lastUpdatedAt = dateProvider()
        currentSession = session
        status = .completed
        return true
    }
}

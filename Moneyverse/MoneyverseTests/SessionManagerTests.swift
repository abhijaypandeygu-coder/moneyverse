import XCTest
@testable import moneyverse

@MainActor
final class SessionManagerTests: XCTestCase {
    func testStartSessionCreatesActiveSession() {
        let manager = SessionManager()

        let session = manager.startSession()

        XCTAssertEqual(manager.status, .active)
        XCTAssertTrue(manager.hasActiveSession)
        XCTAssertEqual(manager.currentSession?.sessionID, session.sessionID)
        XCTAssertEqual(session.currentStage, .dashboard)
        XCTAssertTrue(session.isActive)
    }

    func testStartSessionPreventsDuplicateActiveSessions() {
        let manager = SessionManager()

        let first = manager.startSession()
        let second = manager.startSession()

        XCTAssertEqual(first.sessionID, second.sessionID)
    }

    func testRestartSessionGeneratesUniqueSessionIdentifier() {
        let manager = SessionManager()

        let first = manager.startSession()
        let restarted = manager.restartSession()

        XCTAssertNotEqual(first.sessionID, restarted.sessionID)
        XCTAssertEqual(manager.status, .active)
        XCTAssertEqual(manager.currentSession?.sessionID, restarted.sessionID)
    }

    func testResetSessionClearsSessionAndSetsNotStarted() {
        let manager = SessionManager()
        manager.startSession()

        manager.resetSession()

        XCTAssertNil(manager.currentSession)
        XCTAssertEqual(manager.status, .notStarted)
        XCTAssertFalse(manager.hasActiveSession)
    }

    func testStateTransitionValidation() {
        let manager = SessionManager()

        // Updating stage or completing without an active session should fail cleanly.
        XCTAssertFalse(manager.updateStage(.worldSurvive))
        XCTAssertFalse(manager.completeSession())

        manager.startSession()
        XCTAssertTrue(manager.updateStage(.worldDetect))
        XCTAssertEqual(manager.currentSession?.currentStage, .worldDetect)

        XCTAssertTrue(manager.completeSession())
        XCTAssertEqual(manager.status, .completed)
        XCTAssertEqual(manager.currentSession?.currentStage, .completed)
        XCTAssertFalse(manager.currentSession?.isActive ?? true)

        // Cannot update stage after completion.
        XCTAssertFalse(manager.updateStage(.worldGrow))
    }
}

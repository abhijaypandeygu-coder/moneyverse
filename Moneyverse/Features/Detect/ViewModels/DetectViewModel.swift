import Foundation
import Observation

public enum DetectScreenState: Equatable {
    case introduction
    case inbox
    case investigating(messageID: String)
    case awarenessDashboard
    case completion
}

/// Master ViewModel for World 02 — DETECT.
@MainActor
@Observable
public final class DetectViewModel {
    public let messages: [SuspiciousMessage]
    public private(set) var sessions: [String: InvestigationSession]
    public private(set) var screenState: DetectScreenState
    public var activeInvestigation: InvestigationViewModel?

    private let financialStateService: FinancialStateService
    private let investigationService: InvestigationService
    private let awarenessService: AwarenessScoringService
    private let onReturnToDashboard: () -> Void

    public init(
        messages: [SuspiciousMessage] = DetectScenarioLibrary.allMessages,
        financialStateService: FinancialStateService,
        investigationService: InvestigationService? = nil,
        awarenessService: AwarenessScoringService = AwarenessScoringService(),
        onReturnToDashboard: @escaping () -> Void
    ) {
        let resolvedInvestigationService = investigationService ?? InvestigationService()
        self.messages = messages
        self.financialStateService = financialStateService
        self.investigationService = resolvedInvestigationService
        self.awarenessService = awarenessService
        self.onReturnToDashboard = onReturnToDashboard

        resolvedInvestigationService.registerMessages(messages, with: financialStateService)
        let loadedSessions = resolvedInvestigationService.loadSessions()
        self.sessions = loadedSessions
        self.screenState = loadedSessions.isEmpty ? .introduction : .inbox
    }

    public var completedCount: Int {
        sessions.values.filter { $0.status == .completed }.count
    }

    public var allInvestigationsCompleted: Bool {
        completedCount >= messages.count && !messages.isEmpty
    }

    public var overallAwarenessScore: AwarenessScore? {
        awarenessService.averageScore(from: Array(sessions.values))
    }

    public func session(for message: SuspiciousMessage) -> InvestigationSession {
        sessions[message.id] ?? InvestigationSession(messageID: message.id)
    }

    public func startInbox() {
        screenState = .inbox
    }

    public func openAwarenessDashboard() {
        screenState = .awarenessDashboard
    }

    public func openCompletion() {
        screenState = .completion
    }

    public func openMessage(_ message: SuspiciousMessage) {
        let currentSession = session(for: message)
        let vm = InvestigationViewModel(
            message: message,
            session: currentSession,
            awarenessService: awarenessService,
            onSessionUpdated: { [weak self] updated in
                guard let self else { return }
                self.sessions[updated.messageID] = updated
                self.investigationService.saveSessions(self.sessions)
            },
            onCommitOutcome: { [weak self] msg, responseType, score in
                guard let self else { return nil }
                let projectedCompleted = self.sessions.values.filter {
                    $0.status == .completed || $0.messageID == msg.id
                }.count
                return try self.investigationService.commitInvestigationOutcome(
                    message: msg,
                    responseType: responseType,
                    score: score,
                    financialStateService: self.financialStateService,
                    completedCount: projectedCompleted,
                    totalCount: self.messages.count
                )
            }
        )
        activeInvestigation = vm
        screenState = .investigating(messageID: message.id)
    }

    public func closeInvestigation() {
        activeInvestigation = nil
        if allInvestigationsCompleted {
            screenState = .completion
        } else {
            screenState = .inbox
        }
    }

    public func returnToDashboard() {
        onReturnToDashboard()
    }

    public func resetDetectProgress() {
        investigationService.clearSessions()
        sessions.removeAll()
        activeInvestigation = nil
        screenState = .introduction
    }
}

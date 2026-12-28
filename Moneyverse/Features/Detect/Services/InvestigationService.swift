import Foundation

/// Persists DETECT investigation sessions, executes responses through Module 4
/// `FinancialStateService`, and updates Module 3 `FinancialSimulationStore`.
@MainActor
public final class InvestigationService {
    public enum Keys {
        public static let sessionsJSON = "moneyverse.detect.investigationSessions"
    }

    private let userDefaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    public func loadSessions() -> [String: InvestigationSession] {
        guard let data = userDefaults.data(forKey: Keys.sessionsJSON),
              let list = try? decoder.decode([InvestigationSession].self, from: data) else {
            return [:]
        }
        return Dictionary(uniqueKeysWithValues: list.map { ($0.messageID, $0) })
    }

    public func saveSessions(_ sessions: [String: InvestigationSession]) {
        let sorted = sessions.values.sorted { $0.messageID < $1.messageID }
        if let data = try? encoder.encode(sorted) {
            userDefaults.set(data, forKey: Keys.sessionsJSON)
        }
    }

    public func clearSessions() {
        userDefaults.removeObject(forKey: Keys.sessionsJSON)
    }

    public func registerMessages(
        _ messages: [SuspiciousMessage],
        with service: FinancialStateService
    ) {
        for message in messages {
            service.decisionEngine.register(message.financialDecision)
        }
    }

    /// Executes the chosen response through Module 4's `DecisionEngine` and updates Module 3 progress.
    public func commitInvestigationOutcome(
        message: SuspiciousMessage,
        responseType: DetectResponseType,
        score: AwarenessScore,
        financialStateService: FinancialStateService,
        completedCount: Int,
        totalCount: Int
    ) throws -> DecisionOutcome? {
        let optionID = responseType.isSafeAction ? "safe_action" : "unsafe_engage"
        let request = DecisionExecutionRequest(
            decisionID: message.financialDecision.decisionID,
            optionID: optionID
        )

        let outcome: DecisionOutcome?
        if financialStateService.historyStore.containsDecision(message.financialDecision.decisionID) {
            outcome = nil
        } else {
            outcome = try financialStateService.executeDecision(request)
        }

        financialStateService.store.applyProfileUpdate { profile in
            if let index = profile.worldProgress.firstIndex(where: { $0.world == .detect }) {
                let total = profile.worldProgress[index].totalScenarios
                let scaled = totalCount > 0
                    ? Int((Double(completedCount) / Double(totalCount) * Double(total)).rounded())
                    : 0
                profile.worldProgress[index].completedScenarios = max(
                    profile.worldProgress[index].completedScenarios,
                    min(total, scaled)
                )
                profile.worldProgress[index].decisionsMade += 1
            }

            if completedCount >= totalCount {
                profile.scenarioProgress.scenariosCompleted = max(
                    profile.scenarioProgress.scenariosCompleted,
                    completedCount
                )
            }
            profile.scenarioProgress.scenariosStarted = max(1, profile.scenarioProgress.scenariosStarted)
        }

        return outcome
    }
}

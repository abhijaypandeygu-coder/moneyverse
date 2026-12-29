import Foundation

/// Evaluates deterministic branch conditions against flags and authoritative `FinancialState`.
public struct ScenarioBranchingEngine: Sendable {
    public init() {}

    public func isChoiceAvailable(
        _ choice: NarrativeChoice,
        flags: Set<String>,
        state: FinancialState
    ) -> Bool {
        choice.conditions.allSatisfy { condition in
            switch condition.kind {
            case .requiresFlag:
                guard let key = condition.flagKey else { return true }
                return flags.contains(key)
            case .forbidsFlag:
                guard let key = condition.flagKey else { return true }
                return !flags.contains(key)
            case .minimumCashMinorUnits:
                guard let threshold = condition.threshold else { return true }
                return state.availableCash.minorUnits >= threshold
            case .minimumSavingsMinorUnits:
                guard let threshold = condition.threshold else { return true }
                return state.savings.minorUnits >= threshold
            }
        }
    }
}

/// Safe typed template substitution using `CurrencyFormatter` (`en_IN`).
public struct NarrativeEngine: Sendable {
    public init() {}

    public func render(
        template: String,
        state: FinancialState,
        stabilityScore: Int,
        previousStabilityScore: Int? = nil
    ) -> String {
        var result = template
        result = result.replacingOccurrences(of: "{remainingCash}", with: state.availableCash.formatted())
        result = result.replacingOccurrences(of: "{savingsBalance}", with: state.savings.formatted())
        result = result.replacingOccurrences(of: "{debtBalance}", with: state.debt.formatted())
        result = result.replacingOccurrences(of: "{netWorth}", with: state.netWorth.formatted())
        result = result.replacingOccurrences(of: "{currentScore}", with: "\(stabilityScore)")
        if let prev = previousStabilityScore {
            result = result.replacingOccurrences(of: "{previousScore}", with: "\(prev)")
        } else {
            result = result.replacingOccurrences(of: "{previousScore}", with: "\(stabilityScore)")
        }
        return result
    }
}

/// Determines scenario availability (`locked`, `available`, `inProgress`, `completed`).
public struct ScenarioProgressionEngine: Sendable {
    public init() {}

    public func status(
        for scenario: NarrativeScenario,
        sessions: [String: NarrativeScenarioSession]
    ) -> ScenarioStatus {
        if let existing = sessions[scenario.id] {
            if existing.status == .completed { return .completed }
            if existing.status == .inProgress { return .inProgress }
        }

        let completedIDs = Set(sessions.values.filter { $0.status == .completed }.map(\.scenarioID))
        let prerequisitesMet = scenario.metadata.prerequisiteScenarioIDs.allSatisfy { completedIDs.contains($0) }
        return prerequisitesMet ? .available : .locked
    }
}

/// Persists mutable scenario sessions separately from immutable `ScenarioCatalog` definitions.
@MainActor
public final class ScenarioSessionService {
    public enum Keys {
        public static let sessionsJSON = "moneyverse.scenarioEngine.sessions"
    }

    private let userDefaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    public func loadSessions() -> [String: NarrativeScenarioSession] {
        guard let data = userDefaults.data(forKey: Keys.sessionsJSON),
              let list = try? decoder.decode([NarrativeScenarioSession].self, from: data) else {
            return [:]
        }
        return Dictionary(uniqueKeysWithValues: list.map { ($0.scenarioID, $0) })
    }

    public func saveSessions(_ sessions: [String: NarrativeScenarioSession]) {
        let sorted = sessions.values.sorted { $0.scenarioID < $1.scenarioID }
        if let data = try? encoder.encode(sorted) {
            userDefaults.set(data, forKey: Keys.sessionsJSON)
        }
    }

    public func clearAll() {
        userDefaults.removeObject(forKey: Keys.sessionsJSON)
    }
}

import Foundation

/// Persistence abstraction for chronological `DecisionHistoryEntry` records.
@MainActor
public protocol DecisionHistoryRepository {
    func loadEntries() throws -> [DecisionHistoryEntry]
    func saveEntries(_ entries: [DecisionHistoryEntry]) throws
    func clearEntries()
}

/// `UserDefaults`-backed JSON repository for decision history.
@MainActor
public final class UserDefaultsDecisionHistoryRepository: DecisionHistoryRepository {
    public enum Keys {
        public static let historyJSON = "moneyverse.simulation.decisionHistory"
    }

    private let userDefaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    public func loadEntries() throws -> [DecisionHistoryEntry] {
        guard let data = userDefaults.data(forKey: Keys.historyJSON) else {
            return []
        }
        return try decoder.decode([DecisionHistoryEntry].self, from: data)
    }

    public func saveEntries(_ entries: [DecisionHistoryEntry]) throws {
        let data = try encoder.encode(entries)
        userDefaults.set(data, forKey: Keys.historyJSON)
    }

    public func clearEntries() {
        userDefaults.removeObject(forKey: Keys.historyJSON)
    }
}

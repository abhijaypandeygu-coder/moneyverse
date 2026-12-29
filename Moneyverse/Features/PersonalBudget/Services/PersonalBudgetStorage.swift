import Foundation

/// Persists the user's own custom monthly budget and expenses strictly on this local device.
@MainActor
public final class PersonalBudgetStorage {
    public enum Keys {
        public static let budgetJSON = "moneyverse.personalBudget.v1"
    }

    private let userDefaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    public func load() -> PersonalBudgetSnapshot {
        guard let data = userDefaults.data(forKey: Keys.budgetJSON),
              let snapshot = try? decoder.decode(PersonalBudgetSnapshot.self, from: data) else {
            return PersonalBudgetSnapshot()
        }
        return snapshot
    }

    public func save(_ snapshot: PersonalBudgetSnapshot) {
        var copy = snapshot
        copy.updatedAt = Date()
        if let data = try? encoder.encode(copy) {
            userDefaults.set(data, forKey: Keys.budgetJSON)
        }
    }

    public func clear() {
        userDefaults.removeObject(forKey: Keys.budgetJSON)
    }
}

import Foundation

/// Persists unlocked achievement timestamps and chronological milestone events.
@MainActor
public final class PerformancePersistenceService {
    public enum Keys {
        public static let unlockedAchievements = "moneyverse.performance.unlockedAchievements"
        public static let milestoneEvents = "moneyverse.performance.milestoneEvents"
    }

    private let userDefaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    public func loadUnlockedDates() -> [String: Date] {
        guard let data = userDefaults.data(forKey: Keys.unlockedAchievements),
              let map = try? decoder.decode([String: Date].self, from: data) else {
            return [:]
        }
        return map
    }

    public func saveUnlockedDates(_ map: [String: Date]) {
        if let data = try? encoder.encode(map) {
            userDefaults.set(data, forKey: Keys.unlockedAchievements)
        }
    }

    public func loadMilestoneEvents() -> [MilestoneEvent] {
        guard let data = userDefaults.data(forKey: Keys.milestoneEvents),
              let list = try? decoder.decode([MilestoneEvent].self, from: data) else {
            return []
        }
        return list
    }

    public func saveMilestoneEvents(_ events: [MilestoneEvent]) {
        if let data = try? encoder.encode(events) {
            userDefaults.set(data, forKey: Keys.milestoneEvents)
        }
    }

    public func clearAll() {
        userDefaults.removeObject(forKey: Keys.unlockedAchievements)
        userDefaults.removeObject(forKey: Keys.milestoneEvents)
    }
}

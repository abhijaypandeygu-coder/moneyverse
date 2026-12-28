import Foundation

/// Persists lesson progress, recently viewed concepts, and dismissed recommendations.
///
/// Opening a lesson marks it `.inProgress`—never automatically `.completed`.
@MainActor
public final class LearningProgressService {
    public enum Keys {
        public static let lessonRecords = "moneyverse.learn.lessonRecords"
        public static let recentConcepts = "moneyverse.learn.recentConceptIDs"
        public static let dismissedRecommendations = "moneyverse.learn.dismissedRecommendations"
    }

    private let userDefaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    public func loadLessonRecords() -> [String: LessonProgressRecord] {
        guard let data = userDefaults.data(forKey: Keys.lessonRecords),
              let list = try? decoder.decode([LessonProgressRecord].self, from: data) else {
            return [:]
        }
        return Dictionary(uniqueKeysWithValues: list.map { ($0.lessonID, $0) })
    }

    public func markLessonOpened(_ lessonID: String, date: Date = Date()) -> LessonProgressRecord {
        var records = loadLessonRecords()
        var record = records[lessonID] ?? LessonProgressRecord(lessonID: lessonID)
        if record.status == .notStarted {
            record.status = .inProgress
            record.openedAt = date
        } else if record.status == .completed || record.status == .revisited {
            record.status = .revisited
            record.revisitCount += 1
        }
        records[lessonID] = record
        saveLessonRecords(records)
        return record
    }

    public func markLessonCompleted(_ lessonID: String, date: Date = Date()) -> LessonProgressRecord {
        var records = loadLessonRecords()
        var record = records[lessonID] ?? LessonProgressRecord(lessonID: lessonID, openedAt: date)
        if record.completedAt == nil {
            record.completedAt = date
            record.status = .completed
        } else {
            record.status = .revisited
            record.revisitCount += 1
        }
        records[lessonID] = record
        saveLessonRecords(records)
        return record
    }

    public func loadRecentConceptIDs() -> [String] {
        userDefaults.stringArray(forKey: Keys.recentConcepts) ?? []
    }

    public func recordConceptViewed(_ conceptID: String) {
        var ids = loadRecentConceptIDs().filter { $0 != conceptID }
        ids.insert(conceptID, at: 0)
        if ids.count > 10 {
            ids = Array(ids.prefix(10))
        }
        userDefaults.set(ids, forKey: Keys.recentConcepts)
    }

    public func loadDismissedRecommendationIDs() -> Set<String> {
        Set(userDefaults.stringArray(forKey: Keys.dismissedRecommendations) ?? [])
    }

    public func dismissRecommendation(_ recommendationID: String) {
        var ids = loadDismissedRecommendationIDs()
        ids.insert(recommendationID)
        userDefaults.set(Array(ids), forKey: Keys.dismissedRecommendations)
    }

    public func clearAll() {
        userDefaults.removeObject(forKey: Keys.lessonRecords)
        userDefaults.removeObject(forKey: Keys.recentConcepts)
        userDefaults.removeObject(forKey: Keys.dismissedRecommendations)
    }

    private func saveLessonRecords(_ records: [String: LessonProgressRecord]) {
        let sorted = records.values.sorted { $0.lessonID < $1.lessonID }
        if let data = try? encoder.encode(sorted) {
            userDefaults.set(data, forKey: Keys.lessonRecords)
        }
    }
}

import Foundation

/// Persists versioned Final Report history records and optional user reflection responses.
@MainActor
public final class FinalReportPersistenceService {
    public enum Keys {
        public static let reportHistoryJSON = "moneyverse.finalReport.history"
        public static let reflectionsJSON = "moneyverse.finalReport.reflections"
    }

    private let userDefaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    // MARK: - Report History

    public func loadHistory() -> [ReportHistoryRecord] {
        guard let data = userDefaults.data(forKey: Keys.reportHistoryJSON),
              let records = try? decoder.decode([ReportHistoryRecord].self, from: data) else {
            return []
        }
        return records
    }

    public func saveRecord(from report: FinalFinancialReport, maxRecords: Int = 20) {
        let record = ReportHistoryRecord(
            reportID: report.reportID,
            schemaVersion: report.schemaVersion,
            sessionID: report.sessionID,
            generatedAt: report.generatedAt,
            totalDecisions: report.decisionSummary.totalDecisions,
            finalNetWorth: report.balanceSummary.finalNetWorth,
            finalStabilityScore: report.reportOutcome.stabilityScore
        )
        var history = loadHistory()
        history.insert(record, at: 0)
        if history.count > max(1, maxRecords) {
            history = Array(history.prefix(max(1, maxRecords)))
        }
        if let data = try? encoder.encode(history) {
            userDefaults.set(data, forKey: Keys.reportHistoryJSON)
        }
    }

    // MARK: - Reflections

    public func loadReflections() -> [String: ReflectionResponse] {
        guard let data = userDefaults.data(forKey: Keys.reflectionsJSON),
              let list = try? decoder.decode([ReflectionResponse].self, from: data) else {
            return [:]
        }
        return Dictionary(uniqueKeysWithValues: list.map { ($0.promptID, $0) })
    }

    public func saveReflection(promptID: String, answer: String, updatedAt: Date = Date()) {
        var reflections = loadReflections()
        let trimmed = answer.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            reflections.removeValue(forKey: promptID)
        } else {
            reflections[promptID] = ReflectionResponse(
                promptID: promptID,
                answer: answer,
                updatedAt: updatedAt
            )
        }
        let sorted = Array(reflections.values).sorted { $0.promptID < $1.promptID }
        if let data = try? encoder.encode(sorted) {
            userDefaults.set(data, forKey: Keys.reflectionsJSON)
        }
    }

    // MARK: - Reset

    public func clearAll() {
        userDefaults.removeObject(forKey: Keys.reportHistoryJSON)
        userDefaults.removeObject(forKey: Keys.reflectionsJSON)
    }
}

import Foundation
import Observation

/// Append-only chronological store for completed decision history entries.
@MainActor
@Observable
public final class DecisionHistoryStore {
    public private(set) var entries: [DecisionHistoryEntry]

    private let repository: any DecisionHistoryRepository

    public init(repository: (any DecisionHistoryRepository)? = nil) {
        let resolvedRepository = repository ?? UserDefaultsDecisionHistoryRepository()
        self.repository = resolvedRepository
        self.entries = (try? resolvedRepository.loadEntries()) ?? []
    }

    public var mostRecentEntry: DecisionHistoryEntry? {
        entries.last
    }

    public func containsExecution(_ executionID: UUID) -> Bool {
        entries.contains { $0.executionID == executionID }
    }

    public func containsDecision(_ decisionID: String) -> Bool {
        entries.contains { $0.decisionID == decisionID }
    }

    /// Appends a new immutable entry chronologically and persists it.
    public func append(_ entry: DecisionHistoryEntry) throws {
        guard !containsExecution(entry.executionID) else {
            throw DecisionEngineError.duplicateExecution(entry.executionID)
        }
        entries.append(entry)
        try repository.saveEntries(entries)
    }

    public func query(_ query: DecisionHistoryQuery = .all) -> [DecisionHistoryEntry] {
        let filtered = entries.filter { entry in
            if let world = query.world, entry.world != world { return false }
            if let scenarioID = query.scenarioID, entry.scenarioID != scenarioID { return false }
            if let category = query.category, entry.category != category { return false }
            if let executionID = query.executionID, entry.executionID != executionID { return false }
            return true
        }
        if let limit = query.limit, limit >= 0 {
            return Array(filtered.suffix(limit))
        }
        return filtered
    }

    public func clear() {
        entries.removeAll()
        repository.clearEntries()
    }
}

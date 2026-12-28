import Foundation

/// Manages confirmed cash-to-savings allocations via Module 4, savings history persistence,
/// and Module 3 `worldProgress[.grow]` synchronization.
@MainActor
public final class SavingsService {
    public enum Keys {
        public static let allocationHistory = "moneyverse.grow.allocationHistory"
        public static let growCompleted = "moneyverse.grow.completed"
    }

    private let userDefaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    public func loadHistory() -> [SavingsAllocationRecord] {
        guard let data = userDefaults.data(forKey: Keys.allocationHistory),
              let records = try? decoder.decode([SavingsAllocationRecord].self, from: data) else {
            return []
        }
        return records
    }

    public func isGrowCompleted() -> Bool {
        userDefaults.bool(forKey: Keys.growCompleted)
    }

    /// Executes a real cash-to-savings transfer through Module 4 `FinancialStateService`,
    /// preserving total assets and net worth.
    @discardableResult
    public func allocateToSavings(
        amount: Money,
        using service: FinancialStateService
    ) throws -> SavingsAllocationRecord {
        let updatedState = try service.transferCashToSavings(amount)
        let record = SavingsAllocationRecord(
            amount: amount,
            resultingSavings: updatedState.savings
        )

        var history = loadHistory()
        history.insert(record, at: 0)
        if let data = try? encoder.encode(history) {
            userDefaults.set(data, forKey: Keys.allocationHistory)
        }

        service.store.applyProfileUpdate { profile in
            if let index = profile.worldProgress.firstIndex(where: { $0.world == .grow }) {
                profile.worldProgress[index].decisionsMade += 1
                profile.worldProgress[index].completedScenarios = max(
                    profile.worldProgress[index].completedScenarios,
                    1
                )
            }
            profile.scenarioProgress.decisionsMade += 1
            profile.scenarioProgress.scenariosStarted = max(1, profile.scenarioProgress.scenariosStarted)
        }

        return record
    }

    public func markGrowCompleted(in service: FinancialStateService) {
        userDefaults.set(true, forKey: Keys.growCompleted)
        service.store.applyProfileUpdate { profile in
            if let index = profile.worldProgress.firstIndex(where: { $0.world == .grow }) {
                profile.worldProgress[index].completedScenarios = profile.worldProgress[index].totalScenarios
            }
            profile.scenarioProgress.scenariosCompleted = max(
                profile.scenarioProgress.scenariosCompleted,
                3
            )
        }
    }

    public func clearGrowProgress() {
        userDefaults.removeObject(forKey: Keys.allocationHistory)
        userDefaults.removeObject(forKey: Keys.growCompleted)
    }
}

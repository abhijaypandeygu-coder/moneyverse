import Foundation

/// Persists and restores SURVIVE's in-progress step, budget plan, and completed decision IDs,
/// and syncs world completion into Module 3's `FinancialSimulationStore`.
public struct SurviveProgressSnapshot: Codable, Equatable, Sendable {
    public var currentStep: SurviveStep
    public var essentialExpenseIndex: Int
    public var completedDecisionIDs: [String]
    public var budgetPlan: BudgetPlan?
    public var isCompleted: Bool

    public init(
        currentStep: SurviveStep = .introduction,
        essentialExpenseIndex: Int = 0,
        completedDecisionIDs: [String] = [],
        budgetPlan: BudgetPlan? = nil,
        isCompleted: Bool = false
    ) {
        self.currentStep = currentStep
        self.essentialExpenseIndex = essentialExpenseIndex
        self.completedDecisionIDs = completedDecisionIDs
        self.budgetPlan = budgetPlan
        self.isCompleted = isCompleted
    }
}

@MainActor
public final class SurviveProgressService {
    public enum Keys {
        public static let progressSnapshot = "moneyverse.survive.progressSnapshot"
    }

    private let userDefaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    public func loadProgress() -> SurviveProgressSnapshot? {
        guard let data = userDefaults.data(forKey: Keys.progressSnapshot) else {
            return nil
        }
        return try? decoder.decode(SurviveProgressSnapshot.self, from: data)
    }

    public func saveProgress(_ snapshot: SurviveProgressSnapshot) {
        if let data = try? encoder.encode(snapshot) {
            userDefaults.set(data, forKey: Keys.progressSnapshot)
        }
    }

    public func clearProgress() {
        userDefaults.removeObject(forKey: Keys.progressSnapshot)
    }

    /// Updates Module 3's `FinancialSimulationStore` when SURVIVE milestones or completion occur.
    public func recordScenarioProgress(
        in store: FinancialSimulationStore,
        completedScenarios: Int,
        markWorldCompleted: Bool = false
    ) {
        store.applyProfileUpdate { profile in
            if let index = profile.worldProgress.firstIndex(where: { $0.world == .survive }) {
                let targetCount = markWorldCompleted ? profile.worldProgress[index].totalScenarios : completedScenarios
                profile.worldProgress[index].completedScenarios = max(
                    profile.worldProgress[index].completedScenarios,
                    targetCount
                )
            }
            if completedScenarios > profile.scenarioProgress.scenariosCompleted {
                profile.scenarioProgress.scenariosCompleted = completedScenarios
            }
            profile.scenarioProgress.scenariosStarted = max(1, profile.scenarioProgress.scenariosStarted)
        }
    }
}

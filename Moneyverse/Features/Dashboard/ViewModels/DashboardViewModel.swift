import Foundation
import Observation
import SwiftUI

/// ViewModel for the main MONEYVERSE Financial Command Centre.
///
/// Reads all financial state, summaries, stability, and progression from the shared
/// `FinancialSimulationStore` and delegates navigation to `AppCoordinator`.
@MainActor
@Observable
public final class DashboardViewModel {
    private let store: FinancialSimulationStore
    private let coordinator: AppCoordinator

    public var dailyDecision: DailyDecision = .sampleSurvivePrompt
    public var isShowingStabilityExplanation = false

    public init(store: FinancialSimulationStore, coordinator: AppCoordinator) {
        self.store = store
        self.coordinator = coordinator
    }

    // MARK: - Observed State

    public var profile: FinancialProfile { store.profile }
    public var summary: FinancialSummary { store.summary }
    public var stability: FinancialStability { store.stability }
    public var journeyProgress: JourneyProgress { store.journeyProgress }
    public var persistenceErrorMessage: String? { store.persistenceErrorMessage }

    public var topGoals: [FinancialGoal] {
        Array(profile.goals.prefix(3))
    }

    public var completedMilestonesCount: Int {
        profile.milestones.filter(\.isCompleted).count
    }

    public var recentInsights: [FinancialInsight] {
        Array(profile.insights.prefix(2))
    }

    public var hasCompletedAnyDecision: Bool {
        profile.scenarioProgress.decisionsMade > 0
    }

    // MARK: - Navigation Actions

    public func openWorld(_ world: WorldIdentifier) {
        coordinator.openRoute(world.route)
    }

    public func openDailyDecisionWorld() {
        coordinator.openRoute(dailyDecision.world.route)
    }

    public func openProfile() {
        coordinator.openRoute(.financialProfile)
    }

    public func openSettings() {
        coordinator.openRoute(.settings)
    }

    public func openInsights() {
        coordinator.openRoute(.insights)
    }

    public func openGoals() {
        coordinator.openRoute(.goals)
    }

    public func openGoalDetail(_ goal: FinancialGoal) {
        coordinator.openRoute(.goalDetail(goal.id))
    }

    public func openDesignLab() {
        coordinator.openRoute(.designSystemPreview)
    }

    public func openLearn() {
        coordinator.openRoute(.learn)
    }

    public func openPerformance() {
        coordinator.openRoute(.performance)
    }

    public func openStories() {
        coordinator.openRoute(.scenarioHub)
    }

    public func openFinalReport() {
        coordinator.openRoute(.finalReport)
    }

    public func openPersonalBudget() {
        coordinator.openRoute(.personalBudget)
    }

    public func toggleAppearance(currentColorScheme: ColorScheme) {
        let target: ThemeMode = currentColorScheme == .dark ? .light : .dark
        coordinator.dependencies.appearanceManager.setThemeMode(target)
    }

    public func dismissError() {
        store.clearError()
    }
}

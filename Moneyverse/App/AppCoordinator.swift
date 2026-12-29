import Foundation
import Observation

/// Centralized application coordinator managing root `AppState`, navigation,
/// onboarding lifecycle, and simulation session orchestration.
@MainActor
@Observable
public final class AppCoordinator {
    public private(set) var appState: AppState
    public let dependencies: AppDependencies

    public var navigationManager: NavigationManager {
        dependencies.navigationManager
    }

    public var sessionManager: SessionManager {
        dependencies.sessionManager
    }

    public var onboardingStorage: OnboardingStorage {
        dependencies.onboardingStorage
    }

    public var financialStore: FinancialSimulationStore {
        dependencies.financialStore
    }

    public var financialStateService: FinancialStateService {
        dependencies.financialStateService
    }

    public init(dependencies: AppDependencies) {
        self.dependencies = dependencies
        self.appState = Self.resolveInitialState(from: dependencies.onboardingStorage)

        if appState == .dashboard {
            dependencies.sessionManager.startSession()
        }
    }

    /// Deterministically resolves the launch screen from persisted onboarding state.
    public static func resolveInitialState(from storage: OnboardingStorage) -> AppState {
        if storage.hasCompletedOnboarding {
            return .dashboard
        }
        if storage.hasEnteredOnboarding {
            return .onboarding
        }
        return .welcome
    }

    // MARK: - Root State Transitions

    /// Transitions from Welcome into Onboarding and records that onboarding has begun
    /// so an interrupted onboarding flow resumes appropriately on relaunch.
    public func enterUniverse() {
        guard appState == .welcome else { return }
        dependencies.onboardingStorage.markOnboardingEntered()
        appState = .onboarding
    }

    /// Completes onboarding if the user has acknowledged the simulation disclaimer,
    /// starts a simulation session, and transitions to the Dashboard.
    @discardableResult
    public func completeOnboarding() -> Bool {
        guard dependencies.onboardingStorage.completeOnboarding() else {
            return false
        }
        dependencies.navigationManager.reset()
        dependencies.sessionManager.startSession()
        appState = .dashboard
        return true
    }

    // MARK: - Navigation Coordination

    /// Pushes a valid route onto the dashboard `NavigationStack` and updates the active session stage.
    @discardableResult
    public func openRoute(_ route: AppRoute) -> Bool {
        guard appState == .dashboard else { return false }

        if route == .dashboard {
            returnToDashboard()
            return true
        }

        guard dependencies.navigationManager.push(route) else {
            return false
        }

        if let stage = route.simulationStage {
            dependencies.sessionManager.updateStage(stage)
        }
        return true
    }

    /// Pops back to the dashboard root and resets the session stage to `.dashboard`.
    public func returnToDashboard() {
        dependencies.navigationManager.returnToDashboard()
        dependencies.sessionManager.updateStage(.dashboard)
    }

    // MARK: - Session & Application Lifecycle

    /// Starts a fresh simulation session, resets the financial profile to initial state,
    /// and clears any pushed world routes.
    public func restartSimulation() {
        dependencies.navigationManager.reset()
        dependencies.sessionManager.restartSession()
        dependencies.financialStateService.resetSimulation()
        SurviveProgressService().clearProgress()
        InvestigationService().clearSessions()
        SavingsService().clearGrowProgress()
        TimelineBranchService().clearAllBranches()
        LearningProgressService().clearAll()
        PerformancePersistenceService().clearAll()
        ScenarioSessionService().clearAll()
        FinalReportPersistenceService().clearAll()
        if dependencies.onboardingStorage.hasCompletedOnboarding {
            appState = .dashboard
        }
    }

    /// Resets the current simulation session, financial profile, and decision history
    /// without deleting onboarding completion or unrelated application preferences.
    public func resetSimulation(destination: AppState? = nil) {
        dependencies.navigationManager.reset()
        dependencies.sessionManager.resetSession()
        dependencies.financialStateService.resetSimulation()
        SurviveProgressService().clearProgress()
        InvestigationService().clearSessions()
        SavingsService().clearGrowProgress()
        TimelineBranchService().clearAllBranches()
        LearningProgressService().clearAll()
        PerformancePersistenceService().clearAll()
        ScenarioSessionService().clearAll()
        FinalReportPersistenceService().clearAll()

        if let destination {
            appState = destination
        }
    }

    /// Explicitly resets all onboarding progress, session state, financial profile,
    /// decision history, and navigation stack, returning the user to Welcome.
    public func performFullApplicationReset() {
        dependencies.navigationManager.reset()
        dependencies.sessionManager.resetSession()
        dependencies.financialStateService.resetSimulation()
        SurviveProgressService().clearProgress()
        InvestigationService().clearSessions()
        SavingsService().clearGrowProgress()
        TimelineBranchService().clearAllBranches()
        LearningProgressService().clearAll()
        PerformancePersistenceService().clearAll()
        ScenarioSessionService().clearAll()
        FinalReportPersistenceService().clearAll()
        dependencies.onboardingStorage.resetOnboarding()
        appState = .welcome
    }

    /// Simulates a clean app relaunch by resetting transient navigation state
    /// and re-resolving the root `AppState` from persisted storage.
    public func relaunch() {
        dependencies.navigationManager.reset()
        appState = Self.resolveInitialState(from: dependencies.onboardingStorage)
        if appState == .dashboard {
            dependencies.sessionManager.startSession()
        }
    }
}

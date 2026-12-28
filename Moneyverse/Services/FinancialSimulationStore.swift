import Foundation
import Observation

/// Central shared source of truth for the user's simulated `FinancialProfile`,
/// derived summaries, stability score, goals, and progression.
///
/// Future world modules (SURVIVE, DETECT, GROW, RIPPLE) submit state updates here
/// rather than mutating UI directly.
@MainActor
@Observable
public final class FinancialSimulationStore {
    public private(set) var profile: FinancialProfile
    public private(set) var summary: FinancialSummary
    public private(set) var stability: FinancialStability
    public private(set) var journeyProgress: JourneyProgress
    public private(set) var persistenceErrorMessage: String?

    public let configuration: SimulationConfiguration

    private let persistence: any FinancialProfilePersisting
    private let summaryService: FinancialSummaryService
    private let stabilityService: StabilityScoreService
    private let progressService: ProgressTrackingService
    private let goalService: GoalTrackingService
    private let dateProvider: () -> Date

    public init(
        configuration: SimulationConfiguration = .default,
        persistence: (any FinancialProfilePersisting)? = nil,
        summaryService: FinancialSummaryService = FinancialSummaryService(),
        stabilityService: StabilityScoreService = StabilityScoreService(),
        progressService: ProgressTrackingService = ProgressTrackingService(),
        goalService: GoalTrackingService = GoalTrackingService(),
        dateProvider: @escaping () -> Date = Date.init
    ) {
        let resolvedPersistence = persistence ?? UserDefaultsFinancialProfilePersistence()
        self.configuration = configuration
        self.persistence = resolvedPersistence
        self.summaryService = summaryService
        self.stabilityService = stabilityService
        self.progressService = progressService
        self.goalService = goalService
        self.dateProvider = dateProvider

        let initialProfile: FinancialProfile
        var initialError: String?
        do {
            if let loaded = try resolvedPersistence.loadProfile() {
                initialProfile = loaded
            } else {
                let fresh = FinancialProfile.initial(configuration: configuration, date: dateProvider())
                try? resolvedPersistence.saveProfile(fresh)
                initialProfile = fresh
            }
        } catch {
            initialProfile = FinancialProfile.initial(configuration: configuration, date: dateProvider())
            initialError = error.localizedDescription
        }

        self.profile = initialProfile
        self.persistenceErrorMessage = initialError
        self.summary = summaryService.summarize(state: initialProfile.financialState, configuration: configuration)
        self.stability = stabilityService.evaluate(
            state: initialProfile.financialState,
            scenarioProgress: initialProfile.scenarioProgress,
            history: initialProfile.stabilityHistory,
            configuration: configuration
        )
        self.journeyProgress = progressService.calculateJourneyProgress(
            worldProgress: initialProfile.worldProgress,
            scenarioProgress: initialProfile.scenarioProgress,
            milestones: initialProfile.milestones
        )
    }

    /// Recomputes derived summary, stability, goals, milestones, and journey progress,
    /// then persists the updated profile.
    public func applyProfileUpdate(_ mutate: (inout FinancialProfile) -> Void) {
        var updated = profile
        mutate(&updated)
        updated.updatedAt = dateProvider()

        updated.goals = goalService.evaluateGoals(
            updated.goals,
            state: updated.financialState,
            worldProgress: updated.worldProgress,
            scenarioProgress: updated.scenarioProgress
        )
        updated.milestones = goalService.evaluateMilestones(
            updated.milestones,
            state: updated.financialState,
            worldProgress: updated.worldProgress,
            scenarioProgress: updated.scenarioProgress,
            configuration: configuration,
            date: dateProvider()
        )

        let evaluatedStability = stabilityService.evaluate(
            state: updated.financialState,
            scenarioProgress: updated.scenarioProgress,
            history: updated.stabilityHistory,
            configuration: configuration
        )
        if updated.stabilityHistory.last != evaluatedStability.score {
            updated.stabilityHistory.append(evaluatedStability.score)
        }

        profile = updated
        recomputeDerivedModels()
        persistCurrentProfile()
    }

    /// Updates the profile's display name without altering financial balances.
    public func updateDisplayName(_ newName: String) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        var updated = profile
        updated.displayName = trimmed
        updated.updatedAt = dateProvider()
        profile = updated
        persistCurrentProfile()
    }

    /// Resets the financial profile back to the configured initial simulation state.
    public func resetProfile() {
        persistence.clearProfile()
        let fresh = FinancialProfile.initial(configuration: configuration, date: dateProvider())
        profile = fresh
        persistenceErrorMessage = nil
        recomputeDerivedModels()
        persistCurrentProfile()
    }

    public func clearError() {
        persistenceErrorMessage = nil
    }

    private func recomputeDerivedModels() {
        summary = summaryService.summarize(state: profile.financialState, configuration: configuration)
        stability = stabilityService.evaluate(
            state: profile.financialState,
            scenarioProgress: profile.scenarioProgress,
            history: profile.stabilityHistory,
            configuration: configuration
        )
        journeyProgress = progressService.calculateJourneyProgress(
            worldProgress: profile.worldProgress,
            scenarioProgress: profile.scenarioProgress,
            milestones: profile.milestones
        )
    }

    private func persistCurrentProfile() {
        do {
            try persistence.saveProfile(profile)
            persistenceErrorMessage = nil
        } catch {
            persistenceErrorMessage = error.localizedDescription
        }
    }
}

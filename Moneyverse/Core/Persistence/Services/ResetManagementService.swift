import Foundation

/// Serializes simulation-only and full-application resets so duplicate or concurrent
/// resets cannot leave MONEYVERSE in a partially cleared state (13.5).
public actor ResetManagementService {
    private var isResetInProgress = false
    private let fileStore: ActorFilePersistenceStore

    public init(fileStore: ActorFilePersistenceStore) {
        self.fileStore = fileStore
    }

    public func isResetting() -> Bool {
        isResetInProgress
    }

    /// Clears simulation-specific state while preserving unrelated app preferences
    /// (appearance, sound, haptics, onboarding completion).
    public func performSimulationReset(
        clearDomainStores: @Sendable () async -> Void
    ) async throws -> ResetOutcome {
        guard !isResetInProgress else {
            throw PersistenceError.resetAlreadyInProgress
        }
        isResetInProgress = true
        defer { isResetInProgress = false }

        await clearDomainStores()
        try await fileStore.delete(forKey: FinancialStatePersistenceCoordinator.Keys.currentState)
        try await fileStore.delete(forKey: FinancialStatePersistenceCoordinator.Keys.checkpointState)
        try await fileStore.delete(forKey: SessionPersistenceService.Keys.activeSession)

        let cleared = DataOwnershipCategory.allCases.filter(\.isSimulationData)
        let preserved = DataOwnershipCategory.allCases.filter { !$0.isSimulationData }

        return ResetOutcome(
            scope: .simulationOnly,
            succeeded: true,
            clearedCategories: cleared,
            preservedCategories: preserved,
            message: "Simulation reset complete. Appearance, sound, and onboarding preferences were preserved.",
            completedAt: Date()
        )
    }

    /// Clears all user-managed data including preferences and onboarding state,
    /// while preserving read-only bundled scenario resources.
    public func performFullReset(
        clearAllStores: @Sendable () async -> Void
    ) async throws -> ResetOutcome {
        guard !isResetInProgress else {
            throw PersistenceError.resetAlreadyInProgress
        }
        isResetInProgress = true
        defer { isResetInProgress = false }

        await clearAllStores()
        try await fileStore.clearAllFiles()

        let cleared = DataOwnershipCategory.allCases.filter(\.isDeletableOnFullReset)
        let preserved = DataOwnershipCategory.allCases.filter { !$0.isDeletableOnFullReset }

        return ResetOutcome(
            scope: .fullApplication,
            succeeded: true,
            clearedCategories: cleared,
            preservedCategories: preserved,
            message: "Full application reset complete. Bundled scenarios remain available.",
            completedAt: Date()
        )
    }
}

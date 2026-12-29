import Foundation

/// Centralized dependency container for MONEYVERSE.
///
/// Dependencies are constructed once at app launch (or injected in tests/previews)
/// rather than instantiated ad-hoc inside SwiftUI views.
@MainActor
public final class AppDependencies {
    public let storageManager: AppStorageManager
    public let onboardingStorage: OnboardingStorage
    public let sessionManager: SessionManager
    public let navigationManager: NavigationManager
    public let appearanceManager: AppearanceManager
    public let soundManager: SoundManager
    public let languageManager: LanguageManager
    public let financialStore: FinancialSimulationStore
    public let financialStateService: FinancialStateService
    public let filePersistenceStore: ActorFilePersistenceStore
    public let financialPersistence: FinancialStatePersistenceCoordinator
    public let sessionPersistence: SessionPersistenceService
    public let resetService: ResetManagementService

    public init(
        storageManager: AppStorageManager,
        onboardingStorage: OnboardingStorage,
        sessionManager: SessionManager,
        navigationManager: NavigationManager,
        appearanceManager: AppearanceManager? = nil,
        soundManager: SoundManager? = nil,
        languageManager: LanguageManager? = nil,
        financialStore: FinancialSimulationStore? = nil,
        financialStateService: FinancialStateService? = nil,
        filePersistenceStore: ActorFilePersistenceStore? = nil
    ) {
        let resolvedStore = financialStore ?? FinancialSimulationStore()
        let resolvedFileStore = filePersistenceStore ?? ActorFilePersistenceStore()
        self.storageManager = storageManager
        self.onboardingStorage = onboardingStorage
        self.sessionManager = sessionManager
        self.navigationManager = navigationManager
        self.appearanceManager = appearanceManager ?? AppearanceManager(storage: storageManager)
        self.soundManager = soundManager ?? SoundManager(storage: storageManager)
        self.languageManager = languageManager ?? LanguageManager()
        self.financialStore = resolvedStore
        self.financialStateService = financialStateService ?? FinancialStateService(store: resolvedStore)
        self.filePersistenceStore = resolvedFileStore
        self.financialPersistence = FinancialStatePersistenceCoordinator(store: resolvedFileStore)
        self.sessionPersistence = SessionPersistenceService(store: resolvedFileStore)
        self.resetService = ResetManagementService(fileStore: resolvedFileStore)
    }

    public static func makeDefault(userDefaults: UserDefaults = .standard) -> AppDependencies {
        let storageManager = AppStorageManager(userDefaults: userDefaults)
        let onboardingStorage = OnboardingStorage(storage: storageManager)
        let sessionManager = SessionManager()
        let navigationManager = NavigationManager()
        let appearanceManager = AppearanceManager(storage: storageManager)
        let soundManager = SoundManager(storage: storageManager)
        let financialStore = FinancialSimulationStore(
            persistence: UserDefaultsFinancialProfilePersistence(userDefaults: userDefaults)
        )
        let historyStore = DecisionHistoryStore(
            repository: UserDefaultsDecisionHistoryRepository(userDefaults: userDefaults)
        )
        let financialStateService = FinancialStateService(
            store: financialStore,
            historyStore: historyStore
        )

        return AppDependencies(
            storageManager: storageManager,
            onboardingStorage: onboardingStorage,
            sessionManager: sessionManager,
            navigationManager: navigationManager,
            appearanceManager: appearanceManager,
            soundManager: soundManager,
            financialStore: financialStore,
            financialStateService: financialStateService
        )
    }
}

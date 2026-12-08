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

    public init(
        storageManager: AppStorageManager,
        onboardingStorage: OnboardingStorage,
        sessionManager: SessionManager,
        navigationManager: NavigationManager
    ) {
        self.storageManager = storageManager
        self.onboardingStorage = onboardingStorage
        self.sessionManager = sessionManager
        self.navigationManager = navigationManager
    }

    public static func makeDefault(userDefaults: UserDefaults = .standard) -> AppDependencies {
        let storageManager = AppStorageManager(userDefaults: userDefaults)
        let onboardingStorage = OnboardingStorage(storage: storageManager)
        let sessionManager = SessionManager()
        let navigationManager = NavigationManager()

        return AppDependencies(
            storageManager: storageManager,
            onboardingStorage: onboardingStorage,
            sessionManager: sessionManager,
            navigationManager: navigationManager
        )
    }
}

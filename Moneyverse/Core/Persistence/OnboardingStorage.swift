import Foundation

/// Persists onboarding progression, disclaimer acknowledgement, and completion state.
///
/// Only clears onboarding state when `resetOnboarding()` is explicitly invoked
/// during a full application reset.
@MainActor
public final class OnboardingStorage {
    public enum Keys {
        public static let hasEnteredOnboarding = "moneyverse.onboarding.hasEntered"
        public static let hasCompletedOnboarding = "moneyverse.onboarding.hasCompleted"
        public static let hasAcknowledgedDisclaimer = "moneyverse.onboarding.hasAcknowledgedDisclaimer"
        public static let currentPageIndex = "moneyverse.onboarding.currentPageIndex"
    }

    private let storage: AppStorageManager

    public init(storage: AppStorageManager) {
        self.storage = storage
    }

    public var hasEnteredOnboarding: Bool {
        storage.bool(forKey: Keys.hasEnteredOnboarding)
    }

    public var hasCompletedOnboarding: Bool {
        storage.bool(forKey: Keys.hasCompletedOnboarding)
    }

    public var hasAcknowledgedDisclaimer: Bool {
        storage.bool(forKey: Keys.hasAcknowledgedDisclaimer)
    }

    public var currentPageIndex: Int {
        max(0, storage.integer(forKey: Keys.currentPageIndex))
    }

    public func markOnboardingEntered() {
        storage.set(true, forKey: Keys.hasEnteredOnboarding)
    }

    public func updatePageIndex(_ index: Int) {
        storage.set(max(0, index), forKey: Keys.currentPageIndex)
    }

    public func setDisclaimerAcknowledged(_ acknowledged: Bool) {
        storage.set(acknowledged, forKey: Keys.hasAcknowledgedDisclaimer)
    }

    /// Marks onboarding complete only when the simulation disclaimer has been acknowledged.
    @discardableResult
    public func completeOnboarding() -> Bool {
        guard hasAcknowledgedDisclaimer else {
            return false
        }
        storage.set(true, forKey: Keys.hasEnteredOnboarding)
        storage.set(true, forKey: Keys.hasCompletedOnboarding)
        return true
    }

    /// Explicitly resets onboarding state without removing unrelated application preferences.
    public func resetOnboarding() {
        storage.removeValue(forKey: Keys.hasEnteredOnboarding)
        storage.removeValue(forKey: Keys.hasCompletedOnboarding)
        storage.removeValue(forKey: Keys.hasAcknowledgedDisclaimer)
        storage.removeValue(forKey: Keys.currentPageIndex)
    }
}

import Foundation
import Observation

/// Coordinates onboarding page progression, persistence, and disclaimer acknowledgement.
@MainActor
@Observable
public final class OnboardingViewModel {
    public let pages: [OnboardingPage] = OnboardingPage.allPages

    public var currentPageIndex: Int {
        didSet {
            let clamped = Self.clampIndex(currentPageIndex, totalPages: pages.count)
            if currentPageIndex != clamped {
                currentPageIndex = clamped
                return
            }
            storage.updatePageIndex(clamped)
        }
    }

    public var isDisclaimerAcknowledged: Bool {
        didSet {
            storage.setDisclaimerAcknowledged(isDisclaimerAcknowledged)
        }
    }

    private let storage: OnboardingStorage
    private let onComplete: () -> Bool

    public init(
        storage: OnboardingStorage,
        onComplete: @escaping () -> Bool
    ) {
        self.storage = storage
        self.onComplete = onComplete
        self.currentPageIndex = Self.clampIndex(storage.currentPageIndex, totalPages: OnboardingPage.allPages.count)
        self.isDisclaimerAcknowledged = storage.hasAcknowledgedDisclaimer
    }

    public var currentPage: OnboardingPage {
        pages[currentPageIndex]
    }

    public var isFirstPage: Bool {
        currentPageIndex == 0
    }

    public var isLastPage: Bool {
        currentPageIndex == pages.count - 1
    }

    public var canSkip: Bool {
        !isLastPage
    }

    public var canStartJourney: Bool {
        isLastPage && isDisclaimerAcknowledged
    }

    public func goNext() {
        guard !isLastPage else { return }
        currentPageIndex += 1
    }

    public func goBack() {
        guard !isFirstPage else { return }
        currentPageIndex -= 1
    }

    /// Skips directly to the final onboarding page so the user still reviews
    /// and acknowledges the required simulation disclaimer before entering.
    public func skipToFinalPage() {
        guard !isLastPage else { return }
        currentPageIndex = pages.count - 1
    }

    @discardableResult
    public func startJourney() -> Bool {
        guard canStartJourney else {
            return false
        }
        return onComplete()
    }

    private static func clampIndex(_ index: Int, totalPages: Int) -> Int {
        min(max(0, index), max(0, totalPages - 1))
    }
}

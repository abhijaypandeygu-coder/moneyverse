import XCTest
@testable import Moneyverse

@MainActor
final class OnboardingTests: XCTestCase {
    private var suiteName: String!
    private var userDefaults: UserDefaults!
    private var storageManager: AppStorageManager!
    private var onboardingStorage: OnboardingStorage!

    override func setUp() {
        super.setUp()
        suiteName = "com.moneyverse.tests.onboarding.\(UUID().uuidString)"
        userDefaults = UserDefaults(suiteName: suiteName)
        userDefaults.removePersistentDomain(forName: suiteName)
        storageManager = AppStorageManager(userDefaults: userDefaults)
        onboardingStorage = OnboardingStorage(storage: storageManager)
    }

    override func tearDown() {
        userDefaults.removePersistentDomain(forName: suiteName)
        onboardingStorage = nil
        storageManager = nil
        userDefaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testPageProgressionAndBounds() {
        let viewModel = OnboardingViewModel(storage: onboardingStorage, onComplete: { true })

        XCTAssertEqual(viewModel.currentPageIndex, 0)
        XCTAssertTrue(viewModel.isFirstPage)
        XCTAssertFalse(viewModel.isLastPage)

        viewModel.goBack()
        XCTAssertEqual(viewModel.currentPageIndex, 0)

        viewModel.goNext()
        XCTAssertEqual(viewModel.currentPageIndex, 1)

        viewModel.goNext()
        XCTAssertEqual(viewModel.currentPageIndex, 2)
        XCTAssertTrue(viewModel.isLastPage)

        viewModel.goNext()
        XCTAssertEqual(viewModel.currentPageIndex, 2)
    }

    func testSkipAdvancesToFinalPageWithoutBypassingDisclaimer() {
        let viewModel = OnboardingViewModel(storage: onboardingStorage, onComplete: {
            self.onboardingStorage.completeOnboarding()
        })

        viewModel.skipToFinalPage()

        XCTAssertEqual(viewModel.currentPageIndex, 2)
        XCTAssertTrue(viewModel.isLastPage)
        XCTAssertFalse(viewModel.canStartJourney)
        XCTAssertFalse(viewModel.startJourney())
    }

    func testDisclaimerAcknowledgementRequiredForCompletion() {
        let viewModel = OnboardingViewModel(storage: onboardingStorage, onComplete: {
            self.onboardingStorage.completeOnboarding()
        })

        viewModel.skipToFinalPage()
        XCTAssertFalse(viewModel.startJourney())
        XCTAssertFalse(onboardingStorage.hasCompletedOnboarding)

        viewModel.isDisclaimerAcknowledged = true
        XCTAssertTrue(viewModel.canStartJourney)
        XCTAssertTrue(viewModel.startJourney())
        XCTAssertTrue(onboardingStorage.hasCompletedOnboarding)
    }

    func testOnboardingProgressPersistsAcrossRelaunch() {
        onboardingStorage.markOnboardingEntered()
        let firstLaunchVM = OnboardingViewModel(storage: onboardingStorage, onComplete: { true })
        firstLaunchVM.goNext()

        let relaunchedStorage = OnboardingStorage(storage: AppStorageManager(userDefaults: userDefaults))
        let relaunchedVM = OnboardingViewModel(storage: relaunchedStorage, onComplete: { true })

        XCTAssertTrue(relaunchedStorage.hasEnteredOnboarding)
        XCTAssertEqual(relaunchedVM.currentPageIndex, 1)
        XCTAssertFalse(relaunchedStorage.hasCompletedOnboarding)
    }
}

import XCTest
@testable import moneyverse

@MainActor
final class AppCoordinatorTests: XCTestCase {
    private var suiteName: String!
    private var userDefaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "com.moneyverse.tests.coordinator.\(UUID().uuidString)"
        userDefaults = UserDefaults(suiteName: suiteName)
        userDefaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        userDefaults.removePersistentDomain(forName: suiteName)
        userDefaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testFirstLaunchRoutesToWelcome() {
        let dependencies = AppDependencies.makeDefault(userDefaults: userDefaults)
        let coordinator = AppCoordinator(dependencies: dependencies)

        XCTAssertEqual(coordinator.appState, .welcome)
        XCTAssertEqual(coordinator.sessionManager.status, .notStarted)
        XCTAssertNil(coordinator.sessionManager.currentSession)
    }

    func testIncompleteOnboardingResumesAtOnboardingOnRelaunch() {
        let dependencies = AppDependencies.makeDefault(userDefaults: userDefaults)
        let coordinator = AppCoordinator(dependencies: dependencies)

        coordinator.enterUniverse()
        XCTAssertEqual(coordinator.appState, .onboarding)

        let relaunchedDependencies = AppDependencies.makeDefault(userDefaults: userDefaults)
        let relaunchedCoordinator = AppCoordinator(dependencies: relaunchedDependencies)

        XCTAssertEqual(relaunchedCoordinator.appState, .onboarding)
    }

    func testCompletedOnboardingRoutesToDashboardOnLaunch() {
        let dependencies = AppDependencies.makeDefault(userDefaults: userDefaults)
        let coordinator = AppCoordinator(dependencies: dependencies)

        coordinator.enterUniverse()
        dependencies.onboardingStorage.setDisclaimerAcknowledged(true)
        let didComplete = coordinator.completeOnboarding()

        XCTAssertTrue(didComplete)
        XCTAssertEqual(coordinator.appState, .dashboard)
        XCTAssertEqual(coordinator.sessionManager.status, .active)

        let relaunchedDependencies = AppDependencies.makeDefault(userDefaults: userDefaults)
        let relaunchedCoordinator = AppCoordinator(dependencies: relaunchedDependencies)

        XCTAssertEqual(relaunchedCoordinator.appState, .dashboard)
        XCTAssertEqual(relaunchedCoordinator.sessionManager.status, .active)
    }

    func testResetSimulationPreservesOnboardingCompletion() {
        let dependencies = AppDependencies.makeDefault(userDefaults: userDefaults)
        let coordinator = AppCoordinator(dependencies: dependencies)

        coordinator.enterUniverse()
        dependencies.onboardingStorage.setDisclaimerAcknowledged(true)
        coordinator.completeOnboarding()
        coordinator.openRoute(.worldSurvive)

        coordinator.resetSimulation()

        XCTAssertTrue(dependencies.onboardingStorage.hasCompletedOnboarding)
        XCTAssertTrue(coordinator.navigationManager.routes.isEmpty)
        XCTAssertEqual(coordinator.sessionManager.status, .notStarted)
        XCTAssertEqual(coordinator.appState, .dashboard)
    }

    func testFullApplicationResetClearsOnboardingAndReturnsToWelcome() {
        let dependencies = AppDependencies.makeDefault(userDefaults: userDefaults)
        let coordinator = AppCoordinator(dependencies: dependencies)

        coordinator.enterUniverse()
        dependencies.onboardingStorage.setDisclaimerAcknowledged(true)
        coordinator.completeOnboarding()
        coordinator.openRoute(.worldGrow)

        coordinator.performFullApplicationReset()

        XCTAssertEqual(coordinator.appState, .welcome)
        XCTAssertFalse(dependencies.onboardingStorage.hasCompletedOnboarding)
        XCTAssertFalse(dependencies.onboardingStorage.hasEnteredOnboarding)
        XCTAssertFalse(dependencies.onboardingStorage.hasAcknowledgedDisclaimer)
        XCTAssertTrue(coordinator.navigationManager.routes.isEmpty)
        XCTAssertEqual(coordinator.sessionManager.status, .notStarted)
    }
}

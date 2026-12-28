import XCTest
@testable import moneyverse

@MainActor
final class FinancialDashboardTests: XCTestCase {
    private var suiteName: String!
    private var userDefaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "com.moneyverse.tests.module3.\(UUID().uuidString)"
        userDefaults = UserDefaults(suiteName: suiteName)
        userDefaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        userDefaults.removePersistentDomain(forName: suiteName)
        userDefaults = nil
        suiteName = nil
        super.tearDown()
    }

    // MARK: - Financial Models & Calculations

    func testInitialFinancialStateAndNetWorthCalculation() {
        let state = FinancialState.initial(from: .default)

        XCTAssertEqual(state.availableCash, Money(rupees: 10_000))
        XCTAssertEqual(state.savings, Money(rupees: 0))
        XCTAssertEqual(state.debt, Money(rupees: 0))
        XCTAssertEqual(state.totalAssets, Money(rupees: 10_000))
        XCTAssertEqual(state.totalLiabilities, Money(rupees: 0))
        XCTAssertEqual(state.netWorth, Money(rupees: 10_000))
    }

    func testAssetsLiabilitiesAndMinorUnitPrecision() {
        let cash = Money(minorUnits: 500_75) // ₹500.75
        let savings = Money(minorUnits: 1_250_25) // ₹1,250.25
        let debt = Money(minorUnits: 300_50) // ₹300.50

        let state = FinancialState(
            availableCash: cash,
            savings: savings,
            debt: debt,
            income: Money(rupees: 5_000),
            expenses: Money(rupees: 2_000)
        )

        XCTAssertEqual(state.totalAssets.minorUnits, 1_751_00)
        XCTAssertEqual(state.totalLiabilities.minorUnits, 300_50)
        XCTAssertEqual(state.netWorth.minorUnits, 1_450_50)
    }

    // MARK: - Stability Scoring

    func testStabilityThresholdsAndInitialBaseline() {
        let service = StabilityScoreService()
        let initialState = FinancialState.initial(from: .default)

        let baseline = service.evaluate(state: initialState, scenarioProgress: ScenarioProgress())
        XCTAssertEqual(baseline.score, 60)
        XCTAssertEqual(baseline.category, .balanced)
        XCTAssertEqual(baseline.trend, .initial)
        XCTAssertFalse(baseline.positiveFactors.isEmpty)
        XCTAssertFalse(baseline.negativeFactors.isEmpty)

        XCTAssertEqual(service.thresholds.category(for: 85), .stable)
        XCTAssertEqual(service.thresholds.category(for: 65), .balanced)
        XCTAssertEqual(service.thresholds.category(for: 45), .vulnerable)
        XCTAssertEqual(service.thresholds.category(for: 20), .critical)
    }

    func testStabilityImprovesWithSavingsAndDropsWithDebt() {
        let service = StabilityScoreService()
        let strongState = FinancialState(
            availableCash: Money(rupees: 20_000),
            savings: Money(rupees: 10_000),
            debt: Money(rupees: 0),
            income: Money(rupees: 15_000),
            expenses: Money(rupees: 8_000)
        )
        let strong = service.evaluate(
            state: strongState,
            scenarioProgress: ScenarioProgress(decisionsMade: 5, correctlyIdentifiedDecisions: 5),
            history: [60, 85]
        )
        XCTAssertGreaterThanOrEqual(strong.score, 80)
        XCTAssertEqual(strong.category, .stable)

        let strainedState = FinancialState(
            availableCash: Money(rupees: 1_000),
            savings: Money(rupees: 0),
            debt: Money(rupees: 15_000),
            income: Money(rupees: 5_000),
            expenses: Money(rupees: 8_000)
        )
        let strained = service.evaluate(state: strainedState, scenarioProgress: ScenarioProgress())
        XCTAssertLessThan(strained.score, 40)
        XCTAssertEqual(strained.category, .critical)
    }

    // MARK: - Progress & Goals

    func testGoalAndMilestoneEvaluationAndJourneyProgress() {
        let persistence = UserDefaultsFinancialProfilePersistence(userDefaults: userDefaults)
        let store = FinancialSimulationStore(persistence: persistence)

        XCTAssertEqual(store.journeyProgress.overallProgress, 0.0)
        XCTAssertEqual(store.profile.milestones.filter(\.isCompleted).count, 0)

        store.applyProfileUpdate { profile in
            profile.financialState.previousAvailableCash = profile.financialState.availableCash
            profile.financialState.availableCash = Money(rupees: 8_000)
            profile.financialState.savings = Money(rupees: 2_000)
            profile.scenarioProgress.scenariosCompleted = 1
            profile.scenarioProgress.decisionsMade = 1
            if let index = profile.worldProgress.firstIndex(where: { $0.world == .survive }) {
                profile.worldProgress[index].completedScenarios = 1
                profile.worldProgress[index].decisionsMade = 1
            }
        }

        XCTAssertEqual(store.summary.cashDelta, Money(rupees: -2_000))
        XCTAssertTrue(store.profile.goals.first(where: { $0.id == "goal.first_savings" })?.isCompleted ?? false)
        XCTAssertTrue(store.profile.milestones.first(where: { $0.id == "milestone.first_thousand_saved" })?.isCompleted ?? false)
        XCTAssertTrue(store.profile.milestones.first(where: { $0.id == "milestone.first_scenario" })?.isCompleted ?? false)
        XCTAssertGreaterThan(store.journeyProgress.overallProgress, 0.0)

        // Verify persistence across store relaunch
        let relaunchedStore = FinancialSimulationStore(persistence: persistence)
        XCTAssertEqual(relaunchedStore.profile.financialState.savings, Money(rupees: 2_000))
        XCTAssertEqual(relaunchedStore.profile.scenarioProgress.scenariosCompleted, 1)
    }

    // MARK: - Persistence Error & Dashboard Navigation

    func testCorruptedPersistenceSurfacesErrorAndFallsBackToInitialProfile() {
        userDefaults.set(Data("corrupted-json".utf8), forKey: UserDefaultsFinancialProfilePersistence.Keys.profileJSON)
        let persistence = UserDefaultsFinancialProfilePersistence(userDefaults: userDefaults)
        let store = FinancialSimulationStore(persistence: persistence)

        XCTAssertNotNil(store.persistenceErrorMessage)
        XCTAssertEqual(store.profile.financialState.availableCash, Money(rupees: 10_000))
    }

    func testDashboardViewModelNavigationActions() {
        let dependencies = AppDependencies.makeDefault(userDefaults: userDefaults)
        let coordinator = AppCoordinator(dependencies: dependencies)
        coordinator.enterUniverse()
        dependencies.onboardingStorage.setDisclaimerAcknowledged(true)
        coordinator.completeOnboarding()

        let viewModel = DashboardViewModel(store: dependencies.financialStore, coordinator: coordinator)

        viewModel.openProfile()
        XCTAssertEqual(coordinator.navigationManager.currentRoute, .financialProfile)

        viewModel.openSettings()
        XCTAssertEqual(coordinator.navigationManager.currentRoute, .settings)

        viewModel.openInsights()
        XCTAssertEqual(coordinator.navigationManager.currentRoute, .insights)

        viewModel.openGoals()
        XCTAssertEqual(coordinator.navigationManager.currentRoute, .goals)

        if let firstGoal = viewModel.topGoals.first {
            viewModel.openGoalDetail(firstGoal)
            XCTAssertEqual(coordinator.navigationManager.currentRoute, .goalDetail(firstGoal.id))
        }

        viewModel.openWorld(.grow)
        XCTAssertEqual(coordinator.navigationManager.currentRoute, .worldGrow)
    }
}

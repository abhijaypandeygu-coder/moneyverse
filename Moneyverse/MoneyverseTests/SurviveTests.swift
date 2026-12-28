import XCTest
@testable import moneyverse

@MainActor
final class SurviveTests: XCTestCase {
    private var suiteName: String!
    private var userDefaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "com.moneyverse.tests.survive.\(UUID().uuidString)"
        userDefaults = UserDefaults(suiteName: suiteName)
        userDefaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        userDefaults.removePersistentDomain(forName: suiteName)
        userDefaults = nil
        suiteName = nil
        super.tearDown()
    }

    private func makeService() -> FinancialStateService {
        let store = FinancialSimulationStore(
            persistence: UserDefaultsFinancialProfilePersistence(userDefaults: userDefaults)
        )
        let historyStore = DecisionHistoryStore(
            repository: UserDefaultsDecisionHistoryRepository(userDefaults: userDefaults)
        )
        return FinancialStateService(store: store, historyStore: historyStore)
    }

    // MARK: - Budget Tests

    func testBudgetAllocationValidationAndRemainingBalance() {
        let vm = BudgetAllocationViewModel(availableCash: Money(rupees: 10_000))
        XCTAssertEqual(vm.plan.totalAllocated, Money(rupees: 10_000))
        XCTAssertEqual(vm.plan.remainingUnallocated, .zeroINR)

        // Reduce discretionary to 0 -> 500 unallocated
        vm.updateAllocation(for: .discretionary, rupees: 0)
        XCTAssertNil(vm.validationErrorMessage)
        XCTAssertEqual(vm.plan.remainingUnallocated, Money(rupees: 500))

        // Exceeding available budget is rejected without corrupting plan
        vm.updateAllocation(for: .food, rupees: 9_000)
        XCTAssertNotNil(vm.validationErrorMessage)
        XCTAssertEqual(vm.plan.amount(for: .food), Money(rupees: 2_500))

        // Negative allocation is rejected
        vm.updateAllocation(for: .transport, rupees: -100)
        XCTAssertNotNil(vm.validationErrorMessage)
        XCTAssertNotNil(vm.confirmPlan())
    }

    // MARK: - Opportunity Cost & Emergency Shortfall Tests

    func testOpportunityCostAndShortfallCalculations() {
        let oppService = OpportunityCostService()
        let state = FinancialState(
            availableCash: Money(rupees: 500),
            savings: Money(rupees: 200),
            debt: .zeroINR,
            income: .zeroINR,
            expenses: .zeroINR
        )
        let cost = oppService.analyze(purchaseAmount: Money(rupees: 1_500), currentState: state)
        XCTAssertTrue(cost.emergencyReserveImpact.contains("₹1,500"))

        let emergencyVM = EmergencyEventViewModel(
            emergencyEvent: SurviveEmergencyEvent(
                event: SurviveEventData.urgentDeviceOrMedicalRepair,
                expenseAmount: Money(rupees: 1_500),
                severity: .urgent
            )
        )
        XCTAssertEqual(emergencyVM.shortfall(for: state), Money(rupees: 800))
        XCTAssertFalse(emergencyVM.canCoverWithCash(state))
        XCTAssertFalse(emergencyVM.canCoverWithSavings(state))
    }

    // MARK: - End-to-End SURVIVE Journey & Module 3/4 Integration

    func testCompleteSurviveJourneyUpdatesModule4HistoryAndModule3Progress() {
        let service = makeService()
        let progressService = SurviveProgressService(userDefaults: userDefaults)
        let vm = SurviveViewModel(
            financialStateService: service,
            progressService: progressService,
            onReturnToDashboard: {}
        )

        XCTAssertEqual(vm.currentStep, .introduction)
        XCTAssertEqual(vm.currentState.availableCash, Money(rupees: 10_000))

        // Step 1 -> Budget
        vm.startScenario()
        XCTAssertEqual(vm.currentStep, .budgetAllocation)

        // Commit default budget (transfers ₹1,500 to emergency reserve savings)
        vm.commitBudgetPlan()
        XCTAssertEqual(vm.currentStep, .essentialExpenses)
        XCTAssertEqual(vm.currentState.availableCash, Money(rupees: 8_500))
        XCTAssertEqual(vm.currentState.savings, Money(rupees: 1_500))

        // Essential Expense 1: Housing (₹3,500)
        vm.selectedEssentialOptionID = "shared_housing"
        vm.submitEssentialDecision()
        XCTAssertNotNil(vm.activeConsequence)
        vm.dismissConsequence()

        // Essential Expense 2: Food (₹2,000)
        vm.selectedEssentialOptionID = "planned_groceries"
        vm.submitEssentialDecision()
        vm.dismissConsequence()

        // Essential Expense 3: Transport (₹900)
        vm.selectedEssentialOptionID = "public_transit_pass"
        vm.submitEssentialDecision()
        vm.dismissConsequence()
        XCTAssertEqual(vm.currentStep, .discretionarySpending)
        XCTAssertEqual(vm.currentState.availableCash, Money(rupees: 2_100))

        // Discretionary: Delay purchase (₹0)
        vm.spendingViewModel.selectedOptionID = "delay_purchase"
        vm.submitDiscretionaryDecision()
        vm.dismissConsequence()
        XCTAssertEqual(vm.currentStep, .emergencyEvent)

        // Emergency Event: Use Emergency Reserve (₹1,500)
        vm.emergencyViewModel.selectedOptionID = "use_emergency_reserve"
        vm.submitEmergencyResolution()
        XCTAssertEqual(vm.currentStep, .completion)
        XCTAssertEqual(vm.currentState.savings, .zeroINR)
        XCTAssertEqual(vm.currentState.availableCash, Money(rupees: 2_100))
        XCTAssertEqual(vm.currentState.debt, .zeroINR)

        // Verify Module 4 history recorded all 5 decisions/events
        XCTAssertEqual(service.retrieveDecisionHistory(DecisionHistoryQuery(world: .survive)).count, 5)

        // Verify Module 3 SURVIVE world progress marked completed
        let surviveProgress = service.store.profile.worldProgress.first(where: { $0.world == .survive })
        XCTAssertEqual(surviveProgress?.status, .completed)

        // Verify interrupted/completed state restores cleanly
        let restoredVM = SurviveViewModel(
            financialStateService: service,
            progressService: progressService,
            onReturnToDashboard: {}
        )
        XCTAssertEqual(restoredVM.currentStep, .completion)
    }
}

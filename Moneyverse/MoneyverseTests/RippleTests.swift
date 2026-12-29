import XCTest
@testable import moneyverse

@MainActor
final class RippleTests: XCTestCase {
    private var suiteName: String!
    private var userDefaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "com.moneyverse.tests.ripple.\(UUID().uuidString)"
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

    // MARK: - Guided Example & Original History Immutability

    func testGuidedBranchAndImmutabilityOfOriginalState() {
        let financialService = makeService()
        let branchService = TimelineBranchService(userDefaults: userDefaults)
        let vm = RippleViewModel(
            financialStateService: financialService,
            branchService: branchService,
            onReturnToDashboard: {}
        )

        let originalCashBefore = financialService.currentFinancialState().availableCash
        vm.runGuidedExampleBranch()

        // Critical Integrity 1: Creating a branch does not mutate original balances
        XCTAssertEqual(financialService.currentFinancialState().availableCash, originalCashBefore)
        XCTAssertEqual(financialService.retrieveDecisionHistory().count, 0)
        XCTAssertEqual(vm.branches.count, 1)
        XCTAssertNotNil(vm.activeComparison)
        XCTAssertNotNil(vm.activeReflection)

        // Alternative branch preserved ₹1,500 in savings vs spending it
        XCTAssertEqual(vm.activeComparison?.netWorthDifference, Money(rupees: 1_500))
        XCTAssertGreaterThan(vm.activeComparison?.stabilityDifference ?? 0, 0)
    }

    // MARK: - Timeline, Branching, Deletion & Persistence

    func testBranchFromRecordedDecisionReplayAndDeletionPreserveOriginalHistory() throws {
        let financialService = makeService()
        let decision = SurviveScenarioData.discretionaryAccessoryDecision
        financialService.decisionEngine.register(decision)

        // Record actual discretionary spending of ₹1,500
        try financialService.executeDecision(
            DecisionExecutionRequest(decisionID: decision.decisionID, optionID: "purchase_now")
        )
        XCTAssertEqual(financialService.currentFinancialState().availableCash, Money(rupees: 8_500))

        let branchService = TimelineBranchService(userDefaults: userDefaults)
        let vm = RippleViewModel(
            financialStateService: financialService,
            branchService: branchService,
            onReturnToDashboard: {}
        )

        XCTAssertEqual(vm.originalTimeline.events.count, 1)
        let event = vm.originalTimeline.events[0]

        // Cross-world consequence generated (SURVIVE -> GROW)
        let consequences = vm.consequences(for: event)
        XCTAssertTrue(consequences.contains(where: { $0.timing == .immediate }))
        XCTAssertTrue(consequences.contains(where: { $0.targetWorld == .grow }))

        // Create branch from recorded decision
        vm.createAlternativeBranch(from: event)
        XCTAssertEqual(vm.branches.count, 1)

        // Authoritative original balance & history remain unchanged
        XCTAssertEqual(financialService.currentFinancialState().availableCash, Money(rupees: 8_500))
        XCTAssertEqual(financialService.retrieveDecisionHistory().count, 1)

        // Replay does not append duplicate transactions
        vm.stepReplayForward()
        vm.restartReplay()
        XCTAssertEqual(financialService.retrieveDecisionHistory().count, 1)

        // Persistence across relaunch
        let relaunchedVM = RippleViewModel(
            financialStateService: financialService,
            branchService: branchService,
            onReturnToDashboard: {}
        )
        XCTAssertEqual(relaunchedVM.branches.count, 1)

        // Deleting alternative branch does not delete original history
        if let branch = relaunchedVM.branches.first {
            relaunchedVM.deleteBranch(branch)
        }
        XCTAssertTrue(relaunchedVM.branches.isEmpty)
        XCTAssertEqual(financialService.retrieveDecisionHistory().count, 1)
    }

    // MARK: - Branch Limit & World Completion

    func testBranchLimitAndWorldCompletionSyncToModule3() throws {
        let financialService = makeService()
        let limitedBranchService = TimelineBranchService(userDefaults: userDefaults, maxBranchCount: 1)
        let vm = RippleViewModel(
            financialStateService: financialService,
            branchService: limitedBranchService,
            onReturnToDashboard: {}
        )

        vm.runGuidedExampleBranch()
        XCTAssertEqual(vm.branches.count, 1)

        // Calling the guided example again reuses the existing branch without duplicating it.
        vm.runGuidedExampleBranch()
        XCTAssertNil(vm.errorMessage)
        XCTAssertEqual(vm.branches.count, 1)

        // Creating a distinct second branch still enforces the configured maxBranchCount limit.
        let snapshot = FinancialStateSnapshot(
            state: financialService.currentFinancialState(),
            stabilityScore: 60
        )
        XCTAssertThrowsError(
            try limitedBranchService.createBranch(
                name: "Second Branch",
                parentTimelineID: TimelineService.originalTimelineID,
                branchingDecisionID: "decision.second",
                startingCheckpointID: "cp.second",
                startingSnapshot: snapshot,
                alternativeActionTitle: "Save ₹500",
                alternativeEffects: [.transferCashToSavings(Money(rupees: 500))],
                world: .grow,
                existingBranches: vm.branches
            )
        )

        vm.goToStep(.completion)
        let rippleProgress = financialService.store.profile.worldProgress.first(where: { $0.world == .ripple })
        XCTAssertEqual(rippleProgress?.status, .completed)
    }
}

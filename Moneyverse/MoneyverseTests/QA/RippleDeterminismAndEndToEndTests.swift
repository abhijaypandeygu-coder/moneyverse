import XCTest
@testable import moneyverse

/// Submodules 14.4, 14.6 & Cross-Module End-to-End Reliability Tests.
final class RippleDeterminismAndEndToEndTests: XCTestCase {
    @MainActor
    func testEndToEndJourneyAcrossEngineRippleReportPersistenceAndReset() async throws {
        let suiteName = "com.moneyverse.qa.e2e.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("MoneyverseE2E-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let fileStore = ActorFilePersistenceStore(baseDirectory: tempDir)
        let financialPersistence = FinancialStatePersistenceCoordinator(store: fileStore)
        let sessionPersistence = SessionPersistenceService(store: fileStore)
        let resetService = ResetManagementService(fileStore: fileStore)
        let branchService = TimelineBranchService(userDefaults: defaults)
        let reportBuilder = FinalReportBuilderService()
        let validation = FinancialValidationEngine()

        // 1. Start at ₹10,000 initial state.
        let s0 = SampleProfileFactory.makeInitialState()
        FinancialInvariantAssertions.assertInvariants(state: s0)
        XCTAssertEqual(s0.availableCash, Money(rupees: 10_000))

        // 2. SURVIVE / GROW: transfer ₹2,000 to savings (internal transfer preserves net worth).
        let s1 = try validation.applyEffects([.transferCashToSavings(Money(rupees: 2_000))], to: s0)
        FinancialInvariantAssertions.assertInvariants(state: s1)
        XCTAssertEqual(s1.netWorth, Money(rupees: 10_000))

        // 3. SURVIVE: ₹1,500 unexpected expense from cash.
        let s2 = try validation.applyEffects([.decreaseCash(Money(rupees: 1_500))], to: s1)
        FinancialInvariantAssertions.assertInvariants(state: s2)
        XCTAssertEqual(s2.netWorth, Money(rupees: 8_500))

        // 4. RIPPLE: create two identical isolated branches from s1 and confirm determinism & isolation.
        let snap0 = FinancialStateSnapshot(state: s0, stabilityScore: 60)
        let snap1 = FinancialStateSnapshot(state: s1, stabilityScore: 72)
        let snap2 = FinancialStateSnapshot(state: s2, stabilityScore: 64)

        let branchA = try branchService.createBranch(
            name: "Skip Expense A",
            parentTimelineID: "original",
            branchingDecisionID: "d.expense",
            startingCheckpointID: "cp.1",
            startingSnapshot: snap1,
            alternativeActionTitle: "Save instead",
            alternativeEffects: [.increaseCash(Money(rupees: 500))],
            world: .ripple,
            existingBranches: []
        )
        let branchB = try branchService.createBranch(
            name: "Skip Expense B",
            parentTimelineID: "original",
            branchingDecisionID: "d.expense",
            startingCheckpointID: "cp.1",
            startingSnapshot: snap1,
            alternativeActionTitle: "Save instead",
            alternativeEffects: [.increaseCash(Money(rupees: 500))],
            world: .ripple,
            existingBranches: [branchA]
        )
        XCTAssertEqual(branchA.resultingSnapshot.netWorth, branchB.resultingSnapshot.netWorth)
        XCTAssertEqual(branchA.resultingSnapshot.stabilityScore, branchB.resultingSnapshot.stabilityScore)
        XCTAssertEqual(s2.netWorth, Money(rupees: 8_500)) // Original untouched.

        // 5. Build Final Report (Module 12) and reconcile with authoritative state.
        let t1 = Date(timeIntervalSince1970: 1_000)
        let t2 = Date(timeIntervalSince1970: 2_000)
        let history = [
            DecisionHistoryEntry(
                executionID: UUID(), decisionID: "d.transfer", optionID: "o1", scenarioID: "grow.1",
                world: .grow, category: .saving, decisionTitle: "Save Reserve", selectedOptionTitle: "Move ₹2,000",
                beforeSnapshot: snap0, afterSnapshot: snap1,
                appliedEffects: [.transferCashToSavings(Money(rupees: 2_000))],
                outcomeNarrative: "Moved to savings.", educationalLesson: "Reserves protect cash flow.",
                eventID: nil, timestamp: t1, status: .succeeded
            ),
            DecisionHistoryEntry(
                executionID: UUID(), decisionID: "d.expense", optionID: "o2", scenarioID: "survive.1",
                world: .survive, category: .emergency, decisionTitle: "Repair Bill", selectedOptionTitle: "Pay ₹1,500",
                beforeSnapshot: snap1, afterSnapshot: snap2,
                appliedEffects: [.decreaseCash(Money(rupees: 1_500))],
                outcomeNarrative: "Paid repair.", educationalLesson: "Unexpected bills test buffers.",
                eventID: nil, timestamp: t2, status: .succeeded
            )
        ]

        let stability = FinancialStability(
            score: 64, previousScore: 72, category: .balanced, trend: .declining,
            history: [60, 72, 64], positiveFactors: [], negativeFactors: [], recommendations: []
        )
        let report = reportBuilder.buildReport(
            sessionID: "e2e.session",
            configuration: .default,
            currentState: s2,
            stability: stability,
            historyEntries: history,
            alternativeBranches: [branchA],
            worldsCompletedCount: 2
        )
        XCTAssertEqual(report.balanceSummary.finalNetWorth, s2.netWorth)
        XCTAssertEqual(report.balanceSummary.internalTransfersToSavings, Money(rupees: 2_000))
        XCTAssertEqual(report.alternativeOutcomes.first?.isHypothetical, true)

        // 6. Persist via Module 13, simulate relaunch, and verify exact recovery.
        try await financialPersistence.saveState(s2, revision: 2, decisionHistoryCount: 2, saveAsCheckpoint: true)
        try await sessionPersistence.saveSession(
            PersistedSessionSnapshot(
                currentWorld: .ripple,
                financialRevision: 2,
                historyRevision: 2,
                executedDecisionIDs: ["d.transfer", "d.expense"],
                status: .active
            )
        )

        let recoveredFinancial = await financialPersistence.recoverState()
        XCTAssertEqual(recoveredFinancial.level, .normal)
        XCTAssertEqual(recoveredFinancial.value?.toFinancialState().netWorth, s2.netWorth)

        let recoveredSession = await sessionPersistence.recoverSession(expectedFinancialRevision: 2)
        XCTAssertEqual(recoveredSession.level, .normal)
        XCTAssertEqual(recoveredSession.value?.executedDecisionIDs.count, 2)

        // 7. Reset simulation only -> preserves unrelated preferences & onboarding.
        let resetOutcome = try await resetService.performSimulationReset {
            await MainActor.run {
                branchService.clearAllBranches()
            }
        }
        XCTAssertTrue(resetOutcome.succeeded)
        XCTAssertTrue(resetOutcome.preservedCategories.contains(.appPreferences))
        XCTAssertTrue(resetOutcome.preservedCategories.contains(.onboardingState))
    }

    func testGrowthCalculationPerformanceBaseline() {
        let calculator = CompoundInterestCalculator()
        let config = InterestConfiguration(
            principal: Money(rupees: 50_000),
            annualRatePercent: 10,
            years: 20,
            compoundingFrequency: .monthly
        )
        measure {
            _ = calculator.compare(configuration: config)
        }
    }
}

import XCTest
@testable import moneyverse

final class FinalReportTests: XCTestCase {
    private let builder = FinalReportBuilderService()

    private func makeSnapshot(
        cash: Int64,
        savings: Int64 = 0,
        debt: Int64 = 0,
        stability: Int = 70,
        time: Date = Date(timeIntervalSince1970: 1_000)
    ) -> FinancialStateSnapshot {
        FinancialStateSnapshot(
            state: FinancialState(
                availableCash: Money(rupees: cash),
                savings: Money(rupees: savings),
                debt: Money(rupees: debt),
                income: .zeroINR,
                expenses: .zeroINR,
                updatedAt: time
            ),
            stabilityScore: stability,
            timestamp: time
        )
    }

    private func makeEntry(
        id: String,
        world: WorldIdentifier = .survive,
        title: String,
        optionTitle: String,
        before: FinancialStateSnapshot,
        after: FinancialStateSnapshot,
        effects: [DecisionEffect],
        timestamp: Date
    ) -> DecisionHistoryEntry {
        DecisionHistoryEntry(
            executionID: UUID(),
            decisionID: id,
            optionID: "opt.\(id)",
            scenarioID: "scenario.\(world.rawValue)",
            world: world,
            category: .saving,
            decisionTitle: title,
            selectedOptionTitle: optionTitle,
            beforeSnapshot: before,
            afterSnapshot: after,
            appliedEffects: effects,
            outcomeNarrative: "Outcome for \(title).",
            educationalLesson: "Lesson for \(title).",
            eventID: nil,
            timestamp: timestamp,
            status: .succeeded
        )
    }

    private func makeStability(score: Int = 72) -> FinancialStability {
        let thresholds = StabilityThresholds.default
        return FinancialStability(
            score: score,
            previousScore: nil,
            category: thresholds.category(for: score),
            trend: .initial,
            history: [score],
            positiveFactors: [],
            negativeFactors: [],
            recommendations: []
        )
    }

    func testInternalTransferIsNotDoubleCountedAsNewWealth() {
        let t0 = Date(timeIntervalSince1970: 1_000)
        let t1 = Date(timeIntervalSince1970: 2_000)
        let before = makeSnapshot(cash: 10_000, savings: 0, debt: 0, stability: 65, time: t0)
        let after = makeSnapshot(cash: 8_000, savings: 2_000, debt: 0, stability: 75, time: t1)

        let entry = makeEntry(
            id: "d.transfer",
            world: .grow,
            title: "Move Cash to Savings",
            optionTitle: "Transfer ₹2,000",
            before: before,
            after: after,
            effects: [.transferCashToSavings(Money(rupees: 2_000))],
            timestamp: t1
        )

        let report = builder.buildReport(
            sessionID: "sess.1",
            configuration: .default,
            currentState: FinancialState(
                availableCash: Money(rupees: 8_000),
                savings: Money(rupees: 2_000),
                debt: .zeroINR,
                income: .zeroINR,
                expenses: .zeroINR,
                updatedAt: t1
            ),
            stability: makeStability(score: 75),
            historyEntries: [entry],
            alternativeBranches: [],
            worldsCompletedCount: 1,
            generatedAt: t1
        )

        XCTAssertEqual(report.balanceSummary.initialNetWorth, Money(rupees: 10_000))
        XCTAssertEqual(report.balanceSummary.finalNetWorth, Money(rupees: 10_000))
        XCTAssertEqual(report.balanceSummary.netWorthChange, .zeroINR)
        XCTAssertEqual(report.balanceSummary.internalTransfersToSavings, Money(rupees: 2_000))
        XCTAssertEqual(report.balanceSummary.cashInflows, .zeroINR)
        XCTAssertEqual(report.balanceSummary.cashOutflows, .zeroINR)
        XCTAssertEqual(report.reportOutcome.internalTransfers, Money(rupees: 2_000))
        XCTAssertEqual(report.reportOutcome.netExternalCashFlow, .zeroINR)
    }

    func testZeroInitialNetWorthPercentageIsSafe() {
        let zeroSummary = FinalBalanceSummary(
            initialCash: .zeroINR,
            finalCash: Money(rupees: 500),
            cashInflows: Money(rupees: 500),
            cashOutflows: .zeroINR,
            initialSavings: .zeroINR,
            finalSavings: .zeroINR,
            savingsContributions: .zeroINR,
            savingsWithdrawals: .zeroINR,
            initialDebt: .zeroINR,
            finalDebt: .zeroINR,
            debtBorrowed: .zeroINR,
            debtRepaid: .zeroINR,
            debtInterestApplied: .zeroINR,
            internalTransfersToSavings: .zeroINR,
            internalTransfersToCash: .zeroINR,
            hasRecordedHistory: true
        )

        XCTAssertNil(zeroSummary.netWorthChangePercent)
        XCTAssertNil(zeroSummary.cashChangePercent)
        XCTAssertEqual(
            FinalBalanceSummary.formattedPercentage(zeroSummary.netWorthChangePercent),
            "N/A (no baseline)"
        )
    }

    func testInsufficientDecisionsMarksPatternInsightsUnavailable() {
        let report = builder.buildReport(
            sessionID: "sess.empty",
            configuration: .default,
            currentState: FinancialState(
                availableCash: Money(rupees: 10_000),
                savings: .zeroINR,
                debt: .zeroINR,
                income: .zeroINR,
                expenses: .zeroINR
            ),
            stability: makeStability(score: 60),
            historyEntries: [],
            alternativeBranches: [],
            worldsCompletedCount: 0
        )

        XCTAssertFalse(report.hasSufficientInsightData)
        XCTAssertTrue(report.insights.isEmpty)
        XCTAssertEqual(report.decisionSummary.totalDecisions, 0)
    }

    func testTurningPointAndStrengthWeaknessGeneration() {
        let t0 = Date(timeIntervalSince1970: 1_000)
        let t1 = Date(timeIntervalSince1970: 2_000)
        let t2 = Date(timeIntervalSince1970: 3_000)

        let s0 = makeSnapshot(cash: 10_000, savings: 0, debt: 0, stability: 60, time: t0)
        let s1 = makeSnapshot(cash: 8_000, savings: 2_000, debt: 0, stability: 72, time: t1)
        let s2 = makeSnapshot(cash: 6_500, savings: 2_000, debt: 0, stability: 64, time: t2)

        let e1 = makeEntry(
            id: "d1",
            world: .grow,
            title: "Build Reserve",
            optionTitle: "Save ₹2,000",
            before: s0,
            after: s1,
            effects: [.transferCashToSavings(Money(rupees: 2_000))],
            timestamp: t1
        )
        let e2 = makeEntry(
            id: "d2",
            world: .survive,
            title: "Unexpected Repair",
            optionTitle: "Pay ₹1,500 Cash",
            before: s1,
            after: s2,
            effects: [.decreaseCash(Money(rupees: 1_500))],
            timestamp: t2
        )

        let report = builder.buildReport(
            sessionID: "sess.2",
            configuration: .default,
            currentState: FinancialState(
                availableCash: Money(rupees: 6_500),
                savings: Money(rupees: 2_000),
                debt: .zeroINR,
                income: .zeroINR,
                expenses: .zeroINR,
                updatedAt: t2
            ),
            stability: makeStability(score: 64),
            historyEntries: [e1, e2],
            alternativeBranches: [],
            worldsCompletedCount: 2,
            generatedAt: t2
        )

        XCTAssertTrue(report.hasSufficientInsightData)
        XCTAssertEqual(report.decisionSummary.turningPoints.count, 2)
        XCTAssertTrue(report.insights.contains(where: { $0.kind == .strength }))
        XCTAssertTrue(report.insights.contains(where: { $0.kind == .weakness }))
        XCTAssertEqual(report.balanceSummary.finalNetWorth, Money(rupees: 8_500))
    }

    func testAlternativeOutcomeRemainsMarkedHypothetical() {
        let now = Date(timeIntervalSince1970: 5_000)
        let startSnap = makeSnapshot(cash: 8_000, savings: 0, debt: 0, stability: 60, time: now)
        let branchSnap = makeSnapshot(cash: 9_500, savings: 0, debt: 0, stability: 70, time: now)

        let branch = TimelineBranch(
            branchID: UUID(),
            name: "Skipped Purchase",
            parentTimelineID: "original",
            branchingDecisionID: "d.purchase",
            startingCheckpointID: "cp.1",
            alternativeActionTitle: "Skip ₹1,500 purchase",
            alternativeEffects: [.increaseCash(Money(rupees: 1_500))],
            createdAt: now,
            startingSnapshot: startSnap,
            resultingSnapshot: branchSnap,
            consequences: [],
            status: .active
        )

        let report = builder.buildReport(
            sessionID: "sess.alt",
            configuration: .default,
            currentState: FinancialState(
                availableCash: Money(rupees: 8_000),
                savings: .zeroINR,
                debt: .zeroINR,
                income: .zeroINR,
                expenses: .zeroINR,
                updatedAt: now
            ),
            stability: makeStability(score: 60),
            historyEntries: [],
            alternativeBranches: [branch],
            worldsCompletedCount: 1,
            generatedAt: now
        )

        XCTAssertEqual(report.alternativeOutcomes.count, 1)
        let alt = report.alternativeOutcomes[0]
        XCTAssertTrue(alt.isHypothetical)
        XCTAssertEqual(alt.comparison.netWorthDifference, Money(rupees: 1_500))
        XCTAssertEqual(report.balanceSummary.finalNetWorth, Money(rupees: 8_000))
    }

    @MainActor
    func testPersistenceSavesAndClearsReflectionsAndSnapshots() {
        let suiteName = "com.moneyverse.tests.finalReport.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let service = FinalReportPersistenceService(userDefaults: defaults)
        service.saveReflection(promptID: "prompt.most_impactful", answer: "Building my reserve early.")

        let loaded = service.loadReflections()
        XCTAssertEqual(loaded["prompt.most_impactful"]?.answer, "Building my reserve early.")

        let report = builder.buildReport(
            sessionID: "sess.persist",
            configuration: .default,
            currentState: FinancialState(
                availableCash: Money(rupees: 10_000),
                savings: .zeroINR,
                debt: .zeroINR,
                income: .zeroINR,
                expenses: .zeroINR
            ),
            stability: makeStability(score: 70),
            historyEntries: [],
            alternativeBranches: [],
            worldsCompletedCount: 0
        )
        service.saveRecord(from: report)
        XCTAssertEqual(service.loadHistory().count, 1)

        service.clearAll()
        XCTAssertTrue(service.loadReflections().isEmpty)
        XCTAssertTrue(service.loadHistory().isEmpty)
    }
}

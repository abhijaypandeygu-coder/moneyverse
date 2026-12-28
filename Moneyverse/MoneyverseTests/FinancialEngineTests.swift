import XCTest
@testable import moneyverse

@MainActor
final class FinancialEngineTests: XCTestCase {
    private var suiteName: String!
    private var userDefaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "com.moneyverse.tests.engine.\(UUID().uuidString)"
        userDefaults = UserDefaults(suiteName: suiteName)
        userDefaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        userDefaults.removePersistentDomain(forName: suiteName)
        userDefaults = nil
        suiteName = nil
        super.tearDown()
    }

    // MARK: - Money Engine

    func testMoneyConversionFormattingAndOverflowDetection() throws {
        XCTAssertEqual(Money(rupees: 1).minorUnits, 100)
        XCTAssertEqual(Money(rupees: 10_000).minorUnits, 1_000_000)

        let sum = try MoneyOperations.add(Money(rupees: 1_500), Money(minorUnits: 50_25))
        XCTAssertEqual(sum.minorUnits, 155_025)

        let diff = try MoneyOperations.subtract(Money(rupees: 1_000), Money(rupees: 250))
        XCTAssertEqual(diff, Money(rupees: 750))

        XCTAssertThrowsError(try Money.fromRupees(Int64.max)) { error in
            XCTAssertEqual(error as? MoneyError, .integerOverflow)
        }

        XCTAssertThrowsError(try MoneyOperations.add(Money(minorUnits: Int64.max), Money(minorUnits: 1))) { error in
            XCTAssertEqual(error as? MoneyError, .integerOverflow)
        }

        let lakh = Money(rupees: 100_000)
        XCTAssertEqual(lakh.formatted(alwaysShowPaise: true), "₹1,00,000.00")

        let scaled = try MoneyOperations.multiply(Money(rupees: 100), by: Decimal(string: "0.055")!, rounding: .halfUp)
        XCTAssertEqual(scaled.minorUnits, 550) // ₹5.50
    }

    // MARK: - Validation Engine & Atomic Transfers

    func testTransferAndRepaymentValidationAndAtomicity() throws {
        let validator = FinancialValidationEngine()
        let initial = FinancialStateFactory.makeInitialState()

        // Valid cash-to-savings transfer preserves total assets & net worth
        let afterTransfer = try validator.applyEffects([.transferCashToSavings(Money(rupees: 2_000))], to: initial)
        XCTAssertEqual(afterTransfer.availableCash, Money(rupees: 8_000))
        XCTAssertEqual(afterTransfer.savings, Money(rupees: 2_000))
        XCTAssertEqual(afterTransfer.totalAssets, Money(rupees: 10_000))
        XCTAssertEqual(afterTransfer.netWorth, Money(rupees: 10_000))

        // Insufficient cash rejects atomically
        XCTAssertThrowsError(
            try validator.applyEffects(
                [.increaseSavings(Money(rupees: 500)), .decreaseCash(Money(rupees: 50_000))],
                to: initial
            )
        ) { error in
            XCTAssertEqual(
                error as? FinancialValidationError,
                .insufficientCash(available: Money(rupees: 10_000), required: Money(rupees: 50_000))
            )
        }

        // Negative amount rejected
        XCTAssertThrowsError(try validator.applyEffects([.increaseCash(Money(minorUnits: -100))], to: initial))

        // Debt creation and repayment validation
        let withDebt = try validator.applyEffects([.increaseDebt(Money(rupees: 3_000))], to: initial)
        XCTAssertEqual(withDebt.debt, Money(rupees: 3_000))
        XCTAssertEqual(withDebt.netWorth, Money(rupees: 7_000))

        XCTAssertThrowsError(
            try validator.applyEffects([.repayDebtFromCash(Money(rupees: 4_000))], to: withDebt)
        ) { error in
            XCTAssertEqual(
                error as? FinancialValidationError,
                .invalidDebtRepayment(outstandingDebt: Money(rupees: 3_000), attemptedRepayment: Money(rupees: 4_000))
            )
        }

        let repaid = try validator.applyEffects([.repayDebtFromCash(Money(rupees: 1_000))], to: withDebt)
        XCTAssertEqual(repaid.availableCash, Money(rupees: 9_000))
        XCTAssertEqual(repaid.debt, Money(rupees: 2_000))
    }

    // MARK: - Decision Engine & History

    func testDecisionEngineExecutionIdempotencyAndHistorySnapshots() throws {
        let store = FinancialSimulationStore(
            persistence: UserDefaultsFinancialProfilePersistence(userDefaults: userDefaults)
        )
        let historyStore = DecisionHistoryStore(
            repository: UserDefaultsDecisionHistoryRepository(userDefaults: userDefaults)
        )
        let service = FinancialStateService(store: store, historyStore: historyStore)

        let decision = FinancialDecision(
            decisionID: "survive.emergency_repair",
            scenarioID: "survive.01",
            world: .survive,
            category: .emergency,
            title: "Unexpected Scooter Repair",
            scenarioDescription: "Your daily commute scooter needs an urgent ₹2,000 repair.",
            options: [
                DecisionOption(
                    optionID: "pay_cash",
                    title: "Pay with available cash",
                    description: "Cover ₹2,000 from cash without taking debt.",
                    effects: [.recordExpense(Money(rupees: 2_000))],
                    consequenceDescription: "Cash decreases by ₹2,000; zero debt added.",
                    educationalLesson: "Paying emergencies in cash avoids compounding interest.",
                    riskLevel: .low,
                    isSoundFinancialChoice: true
                ),
                DecisionOption(
                    optionID: "borrow",
                    title: "Borrow ₹2,000",
                    description: "Use high-cost credit.",
                    effects: [.increaseDebt(Money(rupees: 2_000))],
                    consequenceDescription: "Debt increases by ₹2,000.",
                    educationalLesson: "Borrowing for small shocks reduces net worth.",
                    riskLevel: .high,
                    isSoundFinancialChoice: false
                )
            ]
        )
        service.decisionEngine.register(decision)

        // Unknown decision & unknown option rejected
        XCTAssertThrowsError(
            try service.executeDecision(DecisionExecutionRequest(decisionID: "unknown", optionID: "pay_cash"))
        )
        XCTAssertThrowsError(
            try service.executeDecision(DecisionExecutionRequest(decisionID: "survive.emergency_repair", optionID: "bad"))
        )
        XCTAssertTrue(service.retrieveDecisionHistory().isEmpty)

        // Valid execution updates store & records immutable before/after snapshots
        let executionID = UUID()
        let outcome = try service.executeDecision(
            DecisionExecutionRequest(executionID: executionID, decisionID: "survive.emergency_repair", optionID: "pay_cash")
        )

        XCTAssertEqual(outcome.previousSnapshot.cashBalance, Money(rupees: 10_000))
        XCTAssertEqual(outcome.resultingSnapshot.cashBalance, Money(rupees: 8_000))
        XCTAssertEqual(outcome.netWorthChange, Money(rupees: -2_000))
        XCTAssertEqual(service.currentFinancialState().availableCash, Money(rupees: 8_000))

        let history = service.retrieveDecisionHistory(DecisionHistoryQuery(world: .survive))
        XCTAssertEqual(history.count, 1)
        XCTAssertEqual(history.first?.executionID, executionID)

        // Duplicate execution ID rejected
        XCTAssertThrowsError(
            try service.executeDecision(
                DecisionExecutionRequest(executionID: executionID, decisionID: "survive.emergency_repair", optionID: "pay_cash")
            )
        ) { error in
            XCTAssertEqual(error as? DecisionEngineError, .duplicateExecution(executionID))
        }
    }

    // MARK: - Event Engine

    func testEventTriggeringResolutionAndDuplicateProtection() throws {
        let store = FinancialSimulationStore(
            persistence: UserDefaultsFinancialProfilePersistence(userDefaults: userDefaults)
        )
        let historyStore = DecisionHistoryStore(
            repository: UserDefaultsDecisionHistoryRepository(userDefaults: userDefaults)
        )
        let service = FinancialStateService(store: store, historyStore: historyStore)

        let event = FinancialEvent(
            eventID: "event.device_repair",
            scenarioID: "survive.02",
            title: "Phone Screen Cracked",
            description: "An accidental drop requires a ₹1,500 repair.",
            category: .deviceRepair,
            trigger: .explicitScenarioInstruction("trigger_repair"),
            resolutionOptions: [
                DecisionOption(
                    optionID: "cash_repair",
                    title: "Pay ₹1,500 from cash",
                    description: "Immediate repair using available cash.",
                    effects: [.recordExpense(Money(rupees: 1_500))],
                    consequenceDescription: "Cash decreases by ₹1,500.",
                    educationalLesson: "Small reserves protect against sudden device costs."
                )
            ],
            world: .survive,
            educationalLesson: "Emergency buffers absorb everyday surprises."
        )
        service.eventEngine.register(event)

        let activated = service.eventEngine.evaluateTriggers(
            for: store.profile,
            instructionID: "trigger_repair"
        )
        XCTAssertEqual(activated.count, 1)
        XCTAssertEqual(activated.first?.status, .active)

        let resolution = try service.applyFinancialEvent(eventID: "event.device_repair", optionID: "cash_repair")
        XCTAssertEqual(resolution.outcome?.resultingSnapshot.cashBalance, Money(rupees: 8_500))
        XCTAssertEqual(service.eventEngine.event(withID: "event.device_repair")?.status, .resolved)

        // Cannot resolve twice
        XCTAssertThrowsError(
            try service.applyFinancialEvent(eventID: "event.device_repair", optionID: "cash_repair")
        ) { error in
            XCTAssertEqual(error as? EventEngineError, .eventAlreadyResolved("event.device_repair"))
        }
    }
}

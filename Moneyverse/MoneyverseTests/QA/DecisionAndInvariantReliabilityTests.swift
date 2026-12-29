import XCTest
@testable import moneyverse

/// Submodule 14.2 — Decision Execution, Atomicity, Paise Precision & Invariant Fuzz Tests.
final class DecisionAndInvariantReliabilityTests: XCTestCase {
    private let validator = FinancialValidationEngine()

    func testDeterministicPropertyFuzzMaintainsAllInvariants() {
        var rng = SeededRandomGenerator(seed: 20_270_101)
        var state = SampleProfileFactory.makeInitialState()
        FinancialInvariantAssertions.assertInvariants(state: state)

        for _ in 0..<100 {
            let amountPaise = Int64(rng.nextInt(in: 100...300_000))
            let money = Money(minorUnits: amountPaise)
            let op = rng.nextInt(in: 0...6)
            let effect: DecisionEffect

            switch op {
            case 0: effect = .increaseCash(money)
            case 1: effect = .decreaseCash(money)
            case 2: effect = .transferCashToSavings(money)
            case 3: effect = .transferSavingsToCash(money)
            case 4: effect = .increaseDebt(money)
            case 5: effect = .repayDebtFromCash(money)
            default: effect = .recordExpense(money)
            }

            let previous = state
            if let next = try? validator.applyEffects([effect], to: state) {
                state = next
                FinancialInvariantAssertions.assertInvariants(state: state)
            } else {
                // Failed operation must never modify the authoritative state.
                XCTAssertEqual(state.availableCash, previous.availableCash)
                XCTAssertEqual(state.savings, previous.savings)
                XCTAssertEqual(state.debt, previous.debt)
                XCTAssertEqual(state.netWorth, previous.netWorth)
            }
        }
    }

    func testMultiEffectFailureIsAtomicAndLeavesStateUnchanged() {
        let initial = FinancialState(
            availableCash: Money(rupees: 2_000),
            savings: Money(rupees: 5_000),
            debt: .zeroINR,
            income: .zeroINR,
            expenses: .zeroINR
        )

        // First effect succeeds (+500 cash -> 2,500), second fails (decrease 3,000 cash).
        XCTAssertThrowsError(
            try validator.applyEffects([
                .increaseCash(Money(rupees: 500)),
                .decreaseCash(Money(rupees: 3_000))
            ], to: initial)
        )

        FinancialInvariantAssertions.assertInvariants(state: initial)
        XCTAssertEqual(initial.availableCash, Money(rupees: 2_000))
        XCTAssertEqual(initial.savings, Money(rupees: 5_000))
    }

    func testPaisePrecisionTransferPreservesAssetsAndNetWorth() throws {
        let initial = FinancialState(
            availableCash: Money(minorUnits: 500_000), // ₹5,000.00
            savings: Money(minorUnits: 123_456),       // ₹1,234.56
            debt: Money(minorUnits: 50_000),           // ₹500.00
            income: .zeroINR,
            expenses: .zeroINR
        )
        let transfer = Money(minorUnits: 123_456) // ₹1,234.56
        let next = try validator.applyEffects([.transferCashToSavings(transfer)], to: initial)

        FinancialInvariantAssertions.assertInvariants(state: next)
        XCTAssertEqual(next.availableCash.minorUnits, 376_544)
        XCTAssertEqual(next.savings.minorUnits, 246_912)
        XCTAssertEqual(next.totalAssets, initial.totalAssets)
        XCTAssertEqual(next.netWorth, initial.netWorth)
    }

    func testZeroTransferAndOverRepaymentAreRejected() {
        let initial = FinancialState(
            availableCash: Money(rupees: 5_000),
            savings: .zeroINR,
            debt: Money(rupees: 1_000),
            income: .zeroINR,
            expenses: .zeroINR
        )

        XCTAssertThrowsError(try validator.applyEffects([.transferCashToSavings(.zeroINR)], to: initial))
        XCTAssertThrowsError(try validator.applyEffects([.repayDebtFromCash(Money(rupees: 1_500))], to: initial))
        XCTAssertThrowsError(try validator.applyEffects([.decreaseCash(Money(rupees: 5_001))], to: initial))
    }
}

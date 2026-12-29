import XCTest
@testable import moneyverse

/// Reusable MONEYVERSE financial invariant assertions and deterministic PRNG (Module 14).
enum FinancialInvariantAssertions {
    static func assertInvariants(
        state: FinancialState,
        stabilityScore: Int? = nil,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertGreaterThanOrEqual(state.availableCash.minorUnits, 0, "Cash must never be negative.", file: file, line: line)
        XCTAssertGreaterThanOrEqual(state.savings.minorUnits, 0, "Savings must never be negative.", file: file, line: line)
        XCTAssertGreaterThanOrEqual(state.debt.minorUnits, 0, "Debt must never be negative.", file: file, line: line)
        XCTAssertEqual(
            state.totalAssets.minorUnits,
            state.availableCash.minorUnits + state.savings.minorUnits,
            "Total assets must equal cash + savings.",
            file: file,
            line: line
        )
        XCTAssertEqual(
            state.netWorth.minorUnits,
            state.availableCash.minorUnits + state.savings.minorUnits - state.debt.minorUnits,
            "Net worth must equal cash + savings - debt.",
            file: file,
            line: line
        )
        if let stabilityScore {
            XCTAssertTrue((0...100).contains(stabilityScore), "Stability score \(stabilityScore) outside 0...100.", file: file, line: line)
        }
    }
}

/// Deterministic linear congruential generator for reproducible property-based tests.
struct SeededRandomGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        self.state = seed
    }

    mutating func nextUInt64() -> UInt64 {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return state
    }

    mutating func nextInt(in range: ClosedRange<Int>) -> Int {
        let span = UInt64(range.upperBound - range.lowerBound + 1)
        let offset = Int(nextUInt64() % span)
        return range.lowerBound + offset
    }
}

import Foundation

/// Compares actual and alternative outcomes like-for-like from the same checkpoint.
public struct FutureComparisonService: Sendable {
    public init() {}

    public func compare(
        primaryLabel: String = "Actual Path",
        primarySnapshot: FinancialStateSnapshot,
        alternativeLabel: String,
        alternativeSnapshot: FinancialStateSnapshot,
        causeDecisionTitle: String,
        checkpointSequence: Int = 1
    ) -> FutureComparison {
        let primary = FinancialOutcomeSnapshot(
            label: primaryLabel,
            isHypothetical: false,
            snapshot: primarySnapshot,
            checkpointSequence: checkpointSequence
        )
        let alternative = FinancialOutcomeSnapshot(
            label: alternativeLabel,
            isHypothetical: true,
            snapshot: alternativeSnapshot,
            checkpointSequence: checkpointSequence
        )

        let cashDiff = alternative.cash - primary.cash
        let savingsDiff = alternative.savings - primary.savings
        let debtDiff = alternative.debt - primary.debt
        let netWorthDiff = alternative.netWorth - primary.netWorth
        let stabDiff = alternative.stabilityScore - primary.stabilityScore

        var diffs: [String] = []
        if !cashDiff.isZero { diffs.append("Cash: \(cashDiff.formatted(showSign: true))") }
        if !savingsDiff.isZero { diffs.append("Savings: \(savingsDiff.formatted(showSign: true))") }
        if !debtDiff.isZero { diffs.append("Debt: \(debtDiff.formatted(showSign: true))") }
        if stabDiff != 0 { diffs.append("Stability: \(stabDiff > 0 ? "+\(stabDiff)" : "\(stabDiff)") pts") }
        if diffs.isEmpty { diffs.append("No net balance difference between paths.") }

        return FutureComparison(
            primaryLabel: primaryLabel,
            alternativeLabel: alternativeLabel,
            primaryOutcome: primary,
            alternativeOutcome: alternative,
            cashDifference: cashDiff,
            savingsDifference: savingsDiff,
            debtDifference: debtDiff,
            netWorthDifference: netWorthDiff,
            stabilityDifference: stabDiff,
            causeDecisionTitle: causeDecisionTitle,
            keyDifferences: diffs
        )
    }
}

import Foundation

/// Computes concrete, educational opportunity cost comparisons for discretionary spending.
public struct OpportunityCostService: Sendable {
    public init() {}

    public func analyze(
        purchaseAmount: Money,
        currentState: FinancialState,
        configuration: SimulationConfiguration = .default
    ) -> OpportunityCost {
        let target = configuration.emergencyReserveTarget
        let combinedSavings = currentState.savings + purchaseAmount
        let reservePercent = target.minorUnits > 0
            ? Int(min(100, (Double(purchaseAmount.minorUnits) / Double(target.minorUnits) * 100.0).rounded()))
            : 0

        let emergencyImpact = "Saving \(purchaseAmount.formatted()) instead of spending it funds \(reservePercent)% of a \(target.formatted()) emergency reserve (bringing savings to \(combinedSavings.formatted()))."
        let essentialComparison = "\(purchaseAmount.formatted()) can cover roughly a week of groceries or essential utility bills."
        let debtNote = currentState.debt.isPositive
            ? "Applying \(purchaseAmount.formatted()) toward debt would reduce your \(currentState.debt.formatted()) liability."
            : "Keeping \(purchaseAmount.formatted()) unspent preserves liquidity against unexpected expenses."

        return OpportunityCost(
            purchaseAmount: purchaseAmount,
            emergencyReserveImpact: emergencyImpact,
            essentialCoverageComparison: essentialComparison,
            debtImpactNote: debtNote
        )
    }
}

import Foundation

/// Pure calculation service transforming `FinancialState` into a `FinancialSummary`.
public struct FinancialSummaryService: Sendable {
    public init() {}

    public func summarize(
        state: FinancialState,
        configuration: SimulationConfiguration = .default
    ) -> FinancialSummary {
        let cashDelta = state.previousAvailableCash.map { state.availableCash - $0 }
        let savingsDelta = state.previousSavings.map { state.savings - $0 }
        let debtDelta = state.previousDebt.map { state.debt - $0 }

        let targetMinor = max(1, configuration.emergencyReserveTarget.minorUnits)
        let savingsProgress = min(max(0.0, Double(state.savings.minorUnits) / Double(targetMinor)), 1.0)

        let debtStatus = resolveDebtStatus(debt: state.debt, totalAssets: state.totalAssets)

        let movementSummary: String?
        if let cashDelta, !cashDelta.isZero {
            movementSummary = "Cash changed by \(cashDelta.formatted(showSign: true)) since your last decision."
        } else if let savingsDelta, !savingsDelta.isZero {
            movementSummary = "Savings changed by \(savingsDelta.formatted(showSign: true)) since your last decision."
        } else {
            movementSummary = nil
        }

        return FinancialSummary(
            availableCash: state.availableCash,
            initialBalance: configuration.initialAvailableCash,
            cashDelta: cashDelta,
            savings: state.savings,
            savingsTarget: configuration.emergencyReserveTarget,
            savingsProgress: savingsProgress,
            savingsDelta: savingsDelta,
            debt: state.debt,
            debtStatus: debtStatus,
            debtDelta: debtDelta,
            totalAssets: state.totalAssets,
            totalLiabilities: state.totalLiabilities,
            netWorth: state.netWorth,
            recentMovementSummary: movementSummary
        )
    }

    private func resolveDebtStatus(debt: Money, totalAssets: Money) -> FinancialSummary.DebtStatus {
        guard debt.minorUnits > 0 else { return .none }
        let assetBase = max(1, totalAssets.minorUnits)
        let ratio = Double(debt.minorUnits) / Double(assetBase)
        if ratio <= 0.25 { return .manageable }
        if ratio <= 0.60 { return .elevated }
        return .critical
    }
}

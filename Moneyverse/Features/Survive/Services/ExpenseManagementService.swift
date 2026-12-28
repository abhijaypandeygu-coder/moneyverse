import Foundation

/// Evaluates budget status from actual `FinancialState` and `BudgetPlan` values.
public struct ExpenseManagementService: Sendable {
    public init() {}

    public func evaluateBudgetStatus(
        state: FinancialState,
        plan: BudgetPlan
    ) -> BudgetStatus {
        if state.availableCash.isZero && state.savings.isZero {
            return .insufficientFunds
        }
        if plan.totalAllocated > plan.totalBudget {
            return .overallocated
        }
        let plannedReserve = plan.amount(for: .emergencyReserve)
        if plannedReserve.isPositive && state.savings.isZero {
            return .emergencyReserveDepleted
        }
        if state.availableCash <= Money(rupees: 1_000) {
            return .nearlyExhausted
        }
        return .withinBudget
    }
}

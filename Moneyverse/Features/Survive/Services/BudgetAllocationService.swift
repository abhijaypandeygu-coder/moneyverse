import Foundation

/// Validates and updates `BudgetPlan` allocations without modifying unrelated categories
/// or prematurely deducting from `FinancialState`.
public struct BudgetAllocationService: Sendable {
    public init() {}

    public func validatePlan(_ plan: BudgetPlan) throws {
        guard plan.totalBudget.minorUnits > 0 else {
            throw BudgetValidationError.noAvailableBudget
        }
        for allocation in plan.allocations {
            if allocation.allocatedAmount.isNegative {
                throw BudgetValidationError.negativeAllocation(allocation.category)
            }
        }
        if plan.totalAllocated > plan.totalBudget {
            throw BudgetValidationError.exceedsAvailableBudget(
                attempted: plan.totalAllocated,
                available: plan.totalBudget
            )
        }
    }

    public func updating(
        plan: BudgetPlan,
        category: BudgetCategory,
        to newAmount: Money
    ) throws -> BudgetPlan {
        guard !newAmount.isNegative else {
            throw BudgetValidationError.negativeAllocation(category)
        }

        var candidate = plan
        guard let index = candidate.allocations.firstIndex(where: { $0.category == category }) else {
            return plan
        }
        candidate.allocations[index].allocatedAmount = newAmount

        if candidate.totalAllocated > candidate.totalBudget {
            throw BudgetValidationError.exceedsAvailableBudget(
                attempted: candidate.totalAllocated,
                available: candidate.totalBudget
            )
        }
        return candidate
    }
}

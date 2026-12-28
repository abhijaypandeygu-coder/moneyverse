import Foundation
import Observation

/// Coordinates interactive budget planning across the six SURVIVE categories.
@MainActor
@Observable
public final class BudgetAllocationViewModel {
    public private(set) var plan: BudgetPlan
    public var validationErrorMessage: String?

    private let allocationService: BudgetAllocationService

    public init(
        availableCash: Money,
        existingPlan: BudgetPlan? = nil,
        allocationService: BudgetAllocationService = BudgetAllocationService()
    ) {
        self.allocationService = allocationService
        self.plan = existingPlan ?? BudgetPlan(totalBudget: availableCash)
    }

    public func updateAllocation(for category: BudgetCategory, rupees: Int64) {
        let newAmount = Money(rupees: rupees, currencyCode: plan.totalBudget.currencyCode)
        do {
            plan = try allocationService.updating(plan: plan, category: category, to: newAmount)
            validationErrorMessage = nil
        } catch {
            validationErrorMessage = error.localizedDescription
        }
    }

    public func adjustAllocation(for category: BudgetCategory, deltaRupees: Int64) {
        let currentRupees = plan.amount(for: category).minorUnits / 100
        updateAllocation(for: category, rupees: currentRupees + deltaRupees)
    }

    public func confirmPlan() -> BudgetPlan? {
        do {
            try allocationService.validatePlan(plan)
            validationErrorMessage = nil
            plan.isCommitted = true
            return plan
        } catch {
            validationErrorMessage = error.localizedDescription
            return nil
        }
    }
}

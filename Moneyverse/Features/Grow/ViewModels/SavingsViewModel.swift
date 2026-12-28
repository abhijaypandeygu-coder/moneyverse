import Foundation
import Observation

/// Manages interactive cash-to-savings allocations via Module 4 `FinancialStateService`.
@MainActor
@Observable
public final class SavingsViewModel {
    public var selectedAmountRupees: Int64
    public private(set) var allocationHistory: [SavingsAllocationRecord]
    public var errorMessage: String?
    public var confirmationMessage: String?

    private let financialStateService: FinancialStateService
    private let savingsService: SavingsService

    public init(
        financialStateService: FinancialStateService,
        savingsService: SavingsService? = nil
    ) {
        let resolvedSavingsService = savingsService ?? SavingsService()
        self.financialStateService = financialStateService
        self.savingsService = resolvedSavingsService
        self.allocationHistory = resolvedSavingsService.loadHistory()

        let cashRupees = financialStateService.currentFinancialState().availableCash.minorUnits / 100
        self.selectedAmountRupees = min(1_000, max(0, cashRupees))
    }

    public var currentState: FinancialState {
        financialStateService.currentFinancialState()
    }

    public var maxAllocatableRupees: Int64 {
        max(0, currentState.availableCash.minorUnits / 100)
    }

    public var totalAllocatedFromHistory: Money {
        allocationHistory.reduce(.zeroINR) { $0 + $1.amount }
    }

    public func confirmAllocation() {
        errorMessage = nil
        confirmationMessage = nil
        let amount = Money(rupees: selectedAmountRupees)

        do {
            let record = try savingsService.allocateToSavings(amount: amount, using: financialStateService)
            allocationHistory = savingsService.loadHistory()
            confirmationMessage = "Transferred \(record.amount.formatted()) to savings. Total savings: \(record.resultingSavings.formatted())."
            let remainingRupees = maxAllocatableRupees
            if selectedAmountRupees > remainingRupees {
                selectedAmountRupees = remainingRupees
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

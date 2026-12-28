import Foundation

/// Centralized validator enforcing financial invariants and atomic candidate-state transitions.
public struct FinancialValidationEngine: Sendable {
    public init() {}

    /// Validates that a `FinancialState` satisfies all balance and accounting invariants.
    public func validateState(_ state: FinancialState) throws {
        if state.availableCash.isNegative {
            throw FinancialValidationError.negativeBalanceInvariantViolation(
                field: "Cash balance",
                value: state.availableCash
            )
        }
        if state.savings.isNegative {
            throw FinancialValidationError.negativeBalanceInvariantViolation(
                field: "Savings balance",
                value: state.savings
            )
        }
        if state.debt.isNegative {
            throw FinancialValidationError.negativeBalanceInvariantViolation(
                field: "Debt balance",
                value: state.debt
            )
        }
        if state.income.isNegative {
            throw FinancialValidationError.negativeBalanceInvariantViolation(
                field: "Income",
                value: state.income
            )
        }
        if state.expenses.isNegative {
            throw FinancialValidationError.negativeBalanceInvariantViolation(
                field: "Expenses",
                value: state.expenses
            )
        }

        let expectedAssets = try MoneyOperations.add(state.availableCash, state.savings)
        let expectedNetWorth = try MoneyOperations.subtract(expectedAssets, state.debt)
        guard state.totalAssets == expectedAssets, state.netWorth == expectedNetWorth else {
            throw FinancialValidationError.invalidNetWorthInvariant
        }
    }

    public func validateStabilityScore(_ score: Int) throws {
        guard (0...100).contains(score) else {
            throw FinancialValidationError.invalidStabilityScore(score)
        }
    }

    /// Atomically applies a sequence of `DecisionEffect`s to a candidate copy of `state`.
    /// If any effect or final invariant fails, throws without mutating the caller's state.
    public func applyEffects(
        _ effects: [DecisionEffect],
        to state: FinancialState,
        timestamp: Date = Date()
    ) throws -> FinancialState {
        var candidate = state
        candidate.previousAvailableCash = state.availableCash
        candidate.previousSavings = state.savings
        candidate.previousDebt = state.debt

        for effect in effects {
            candidate = try applySingleEffect(effect, to: candidate)
        }

        candidate.updatedAt = timestamp
        try validateState(candidate)
        return candidate
    }

    private func applySingleEffect(
        _ effect: DecisionEffect,
        to state: FinancialState
    ) throws -> FinancialState {
        var next = state
        let currency = state.availableCash.currencyCode

        switch effect {
        case .increaseCash(let amount):
            try verifyNonNegative(amount, expectedCurrency: currency)
            next.availableCash = try MoneyOperations.add(next.availableCash, amount)

        case .decreaseCash(let amount):
            try verifyNonNegative(amount, expectedCurrency: currency)
            guard next.availableCash >= amount else {
                throw FinancialValidationError.insufficientCash(available: next.availableCash, required: amount)
            }
            next.availableCash = try MoneyOperations.subtract(next.availableCash, amount)

        case .increaseSavings(let amount):
            try verifyNonNegative(amount, expectedCurrency: currency)
            next.savings = try MoneyOperations.add(next.savings, amount)

        case .decreaseSavings(let amount):
            try verifyNonNegative(amount, expectedCurrency: currency)
            guard next.savings >= amount else {
                throw FinancialValidationError.insufficientSavings(available: next.savings, required: amount)
            }
            next.savings = try MoneyOperations.subtract(next.savings, amount)

        case .increaseDebt(let amount), .applyDebtInterest(let amount):
            try verifyNonNegative(amount, expectedCurrency: currency)
            next.debt = try MoneyOperations.add(next.debt, amount)

        case .decreaseDebt(let amount):
            try verifyNonNegative(amount, expectedCurrency: currency)
            guard next.debt >= amount else {
                throw FinancialValidationError.invalidDebtRepayment(outstandingDebt: next.debt, attemptedRepayment: amount)
            }
            next.debt = try MoneyOperations.subtract(next.debt, amount)

        case .recordIncome(let amount):
            try verifyNonNegative(amount, expectedCurrency: currency)
            next.income = try MoneyOperations.add(next.income, amount)
            next.availableCash = try MoneyOperations.add(next.availableCash, amount)

        case .recordExpense(let amount):
            try verifyNonNegative(amount, expectedCurrency: currency)
            guard next.availableCash >= amount else {
                throw FinancialValidationError.insufficientCash(available: next.availableCash, required: amount)
            }
            next.expenses = try MoneyOperations.add(next.expenses, amount)
            next.availableCash = try MoneyOperations.subtract(next.availableCash, amount)

        case .transferCashToSavings(let amount):
            try verifyPositiveTransfer(amount, expectedCurrency: currency)
            guard next.availableCash >= amount else {
                throw FinancialValidationError.insufficientCash(available: next.availableCash, required: amount)
            }
            next.availableCash = try MoneyOperations.subtract(next.availableCash, amount)
            next.savings = try MoneyOperations.add(next.savings, amount)

        case .transferSavingsToCash(let amount):
            try verifyPositiveTransfer(amount, expectedCurrency: currency)
            guard next.savings >= amount else {
                throw FinancialValidationError.insufficientSavings(available: next.savings, required: amount)
            }
            next.savings = try MoneyOperations.subtract(next.savings, amount)
            next.availableCash = try MoneyOperations.add(next.availableCash, amount)

        case .repayDebtFromCash(let amount):
            try verifyPositiveTransfer(amount, expectedCurrency: currency)
            guard next.availableCash >= amount else {
                throw FinancialValidationError.insufficientCash(available: next.availableCash, required: amount)
            }
            guard next.debt >= amount else {
                throw FinancialValidationError.invalidDebtRepayment(outstandingDebt: next.debt, attemptedRepayment: amount)
            }
            next.availableCash = try MoneyOperations.subtract(next.availableCash, amount)
            next.debt = try MoneyOperations.subtract(next.debt, amount)
        }

        return next
    }

    private func verifyNonNegative(_ amount: Money, expectedCurrency: String) throws {
        guard amount.currencyCode == expectedCurrency else {
            throw FinancialValidationError.currencyMismatch(expected: expectedCurrency, actual: amount.currencyCode)
        }
        guard !amount.isNegative else {
            throw FinancialValidationError.negativeAmount(amount)
        }
    }

    private func verifyPositiveTransfer(_ amount: Money, expectedCurrency: String) throws {
        try verifyNonNegative(amount, expectedCurrency: expectedCurrency)
        guard amount.isPositive else {
            throw FinancialValidationError.nonPositiveTransferAmount(amount)
        }
    }
}

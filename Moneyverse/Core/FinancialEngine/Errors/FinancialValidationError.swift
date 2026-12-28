import Foundation

/// Typed validation errors protecting financial state invariants.
public enum FinancialValidationError: LocalizedError, Equatable, Sendable {
    case negativeAmount(Money)
    case nonPositiveTransferAmount(Money)
    case insufficientCash(available: Money, required: Money)
    case insufficientSavings(available: Money, required: Money)
    case invalidDebtRepayment(outstandingDebt: Money, attemptedRepayment: Money)
    case negativeBalanceInvariantViolation(field: String, value: Money)
    case invalidNetWorthInvariant
    case invalidStabilityScore(Int)
    case currencyMismatch(expected: String, actual: String)

    public var errorDescription: String? {
        switch self {
        case .negativeAmount(let amount):
            return "Negative transaction amount (\(amount.formatted())) is not permitted."
        case .nonPositiveTransferAmount(let amount):
            return "Transfer amount (\(amount.formatted())) must be greater than zero."
        case .insufficientCash(let available, let required):
            return "Insufficient cash: \(available.formatted()) available, \(required.formatted()) required."
        case .insufficientSavings(let available, let required):
            return "Insufficient savings: \(available.formatted()) available, \(required.formatted()) required."
        case .invalidDebtRepayment(let outstanding, let attempted):
            return "Repayment of \(attempted.formatted()) exceeds outstanding debt of \(outstanding.formatted())."
        case .negativeBalanceInvariantViolation(let field, let value):
            return "\(field) cannot become negative (\(value.formatted()))."
        case .invalidNetWorthInvariant:
            return "Net worth invariant failed: Total Assets minus Total Liabilities mismatch."
        case .invalidStabilityScore(let score):
            return "Stability score \(score) is outside the valid 0-100 range."
        case .currencyMismatch(let expected, let actual):
            return "Currency mismatch: expected \(expected), got \(actual)."
        }
    }
}

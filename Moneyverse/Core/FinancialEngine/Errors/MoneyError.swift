import Foundation

/// Typed errors produced by monetary arithmetic and currency operations.
public enum MoneyError: LocalizedError, Equatable, Sendable {
    case integerOverflow
    case negativeAmountNotAllowed
    case currencyMismatch(expected: String, actual: String)
    case invalidScaleFactor

    public var errorDescription: String? {
        switch self {
        case .integerOverflow:
            return "Monetary calculation exceeded the supported integer range."
        case .negativeAmountNotAllowed:
            return "A non-negative monetary amount is required."
        case .currencyMismatch(let expected, let actual):
            return "Currency mismatch: expected \(expected) but received \(actual)."
        case .invalidScaleFactor:
            return "Invalid multiplier or divisor in monetary calculation."
        }
    }
}

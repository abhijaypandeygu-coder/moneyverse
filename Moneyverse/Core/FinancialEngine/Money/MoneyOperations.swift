import Foundation

/// Overflow-checked, currency-validated arithmetic and scaling operations on `Money`.
public enum MoneyOperations {
    public static func add(_ lhs: Money, _ rhs: Money) throws -> Money {
        try verifySameCurrency(lhs, rhs)
        let (sum, overflow) = lhs.minorUnits.addingReportingOverflow(rhs.minorUnits)
        guard !overflow else { throw MoneyError.integerOverflow }
        return Money(minorUnits: sum, currencyCode: lhs.currencyCode)
    }

    public static func subtract(_ lhs: Money, _ rhs: Money) throws -> Money {
        try verifySameCurrency(lhs, rhs)
        let (diff, overflow) = lhs.minorUnits.subtractingReportingOverflow(rhs.minorUnits)
        guard !overflow else { throw MoneyError.integerOverflow }
        return Money(minorUnits: diff, currencyCode: lhs.currencyCode)
    }

    public static func multiply(_ amount: Money, by factor: Int64) throws -> Money {
        let (product, overflow) = amount.minorUnits.multipliedReportingOverflow(by: factor)
        guard !overflow else { throw MoneyError.integerOverflow }
        return Money(minorUnits: product, currencyCode: amount.currencyCode)
    }

    /// Scales a monetary amount by a `Decimal` factor (e.g., interest rate) using an explicit rounding policy.
    public static func multiply(
        _ amount: Money,
        by factor: Decimal,
        rounding: MoneyRoundingPolicy = .halfUp
    ) throws -> Money {
        guard !factor.isNaN, factor.isFinite else {
            throw MoneyError.invalidScaleFactor
        }
        let scaled = Decimal(amount.minorUnits) * factor
        let maxDecimal = Decimal(Int64.max)
        let minDecimal = Decimal(Int64.min)
        guard scaled <= maxDecimal, scaled >= minDecimal else {
            throw MoneyError.integerOverflow
        }
        let roundedMinor = rounding.round(scaled)
        return Money(minorUnits: roundedMinor, currencyCode: amount.currencyCode)
    }

    public static func verifySameCurrency(_ lhs: Money, _ rhs: Money) throws {
        guard lhs.currencyCode == rhs.currencyCode else {
            throw MoneyError.currencyMismatch(expected: lhs.currencyCode, actual: rhs.currencyCode)
        }
    }
}

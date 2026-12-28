import Foundation

/// Exact monetary representation using integer minor units (1 rupee = 100 paise)
/// to eliminate binary floating-point rounding errors.
public struct Money: Codable, Equatable, Hashable, Sendable, Comparable {
    public let minorUnits: Int64
    public let currencyCode: String

    public init(minorUnits: Int64, currencyCode: String = "INR") {
        self.minorUnits = minorUnits
        self.currencyCode = currencyCode
    }

    /// Explicit conversion from whole rupees to integer paise with overflow detection.
    public init(rupees: Int64, currencyCode: String = "INR") {
        let (paise, overflow) = rupees.multipliedReportingOverflow(by: 100)
        self.minorUnits = overflow ? (rupees >= 0 ? Int64.max : Int64.min) : paise
        self.currencyCode = currencyCode
    }

    /// Safe throwing initializer from whole rupees detecting integer overflow.
    public static func fromRupees(_ rupees: Int64, currencyCode: String = "INR") throws -> Money {
        let (paise, overflow) = rupees.multipliedReportingOverflow(by: 100)
        guard !overflow else { throw MoneyError.integerOverflow }
        return Money(minorUnits: paise, currencyCode: currencyCode)
    }

    public static let zeroINR = Money(minorUnits: 0, currencyCode: "INR")

    public var majorValue: Decimal {
        Decimal(minorUnits) / 100
    }

    public var isZero: Bool { minorUnits == 0 }
    public var isPositive: Bool { minorUnits > 0 }
    public var isNegative: Bool { minorUnits < 0 }

    public static func < (lhs: Money, rhs: Money) -> Bool {
        lhs.minorUnits < rhs.minorUnits
    }

    public static func + (lhs: Money, rhs: Money) -> Money {
        let (sum, overflow) = lhs.minorUnits.addingReportingOverflow(rhs.minorUnits)
        return Money(minorUnits: overflow ? Int64.max : sum, currencyCode: lhs.currencyCode)
    }

    public static func - (lhs: Money, rhs: Money) -> Money {
        let (diff, overflow) = lhs.minorUnits.subtractingReportingOverflow(rhs.minorUnits)
        return Money(minorUnits: overflow ? Int64.min : diff, currencyCode: lhs.currencyCode)
    }

    public func formatted(showSign: Bool = false, alwaysShowPaise: Bool = false) -> String {
        CurrencyFormatter.format(self, showSign: showSign, alwaysShowPaise: alwaysShowPaise)
    }
}

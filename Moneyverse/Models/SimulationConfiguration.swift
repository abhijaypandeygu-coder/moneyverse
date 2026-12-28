import Foundation

/// Exact monetary representation using integer minor units (e.g., paise for INR)
/// to avoid binary floating-point rounding errors in financial calculations.
public struct Money: Codable, Equatable, Hashable, Sendable, Comparable {
    public let minorUnits: Int64
    public let currencyCode: String

    public init(minorUnits: Int64, currencyCode: String = "INR") {
        self.minorUnits = minorUnits
        self.currencyCode = currencyCode
    }

    public init(rupees: Int64, currencyCode: String = "INR") {
        self.minorUnits = rupees * 100
        self.currencyCode = currencyCode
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
        Money(minorUnits: lhs.minorUnits + rhs.minorUnits, currencyCode: lhs.currencyCode)
    }

    public static func - (lhs: Money, rhs: Money) -> Money {
        Money(minorUnits: lhs.minorUnits - rhs.minorUnits, currencyCode: lhs.currencyCode)
    }

    public func formatted(showSign: Bool = false) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currencyCode
        formatter.locale = currencyCode == "INR" ? Locale(identifier: "en_IN") : Locale.current
        let hasFraction = abs(minorUnits % 100) != 0
        formatter.minimumFractionDigits = hasFraction ? 2 : 0
        formatter.maximumFractionDigits = hasFraction ? 2 : 0

        let absoluteDecimal = Decimal(abs(minorUnits)) / 100
        let base = formatter.string(from: absoluteDecimal as NSDecimalNumber) ?? "₹\(abs(minorUnits) / 100)"

        if minorUnits < 0 {
            return "-\(base)"
        }
        if showSign && minorUnits > 0 {
            return "+\(base)"
        }
        return base
    }
}

/// Configurable starting values and rules for the MONEYVERSE financial simulation.
public struct SimulationConfiguration: Codable, Equatable, Sendable {
    public let currencyCode: String
    public let initialAvailableCash: Money
    public let initialSavings: Money
    public let initialDebt: Money
    public let initialIncome: Money
    public let initialExpenses: Money
    public let emergencyReserveTarget: Money

    public init(
        currencyCode: String = "INR",
        initialAvailableCash: Money = Money(rupees: 10_000),
        initialSavings: Money = Money(rupees: 0),
        initialDebt: Money = Money(rupees: 0),
        initialIncome: Money = Money(rupees: 0),
        initialExpenses: Money = Money(rupees: 0),
        emergencyReserveTarget: Money = Money(rupees: 5_000)
    ) {
        self.currencyCode = currencyCode
        self.initialAvailableCash = initialAvailableCash
        self.initialSavings = initialSavings
        self.initialDebt = initialDebt
        self.initialIncome = initialIncome
        self.initialExpenses = initialExpenses
        self.emergencyReserveTarget = emergencyReserveTarget
    }

    public static let `default` = SimulationConfiguration()
}

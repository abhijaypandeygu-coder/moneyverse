import Foundation

/// Input assumptions for inflation and purchasing-power modeling.
public struct InflationConfiguration: Codable, Equatable, Sendable {
    public var presentAmount: Money
    public var annualInflationPercent: Decimal
    public var years: Int
    public var nominalReturnPercent: Decimal

    public init(
        presentAmount: Money = Money(rupees: 10_000),
        annualInflationPercent: Decimal = 6,
        years: Int = 5,
        nominalReturnPercent: Decimal = 4
    ) {
        self.presentAmount = presentAmount
        self.annualInflationPercent = max(0, annualInflationPercent)
        self.years = max(0, years)
        self.nominalReturnPercent = max(0, nominalReturnPercent)
    }
}

/// Output showing future basket cost, purchasing-power erosion, and real annual return.
public struct InflationResult: Equatable, Sendable {
    public let presentAmount: Money
    public let futureBasketCost: Money
    public let purchasingPowerInTodayMoney: Money
    public let nominalGrownAmount: Money
    public let realGrownAmount: Money
    public let realAnnualReturnPercent: Decimal
    public let losesPurchasingPower: Bool
}

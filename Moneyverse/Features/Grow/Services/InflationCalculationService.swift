import Foundation

/// Calculates inflation-adjusted purchasing power, future basket cost, and real returns.
public struct InflationCalculationService: Sendable {
    public init() {}

    public func evaluate(configuration: InflationConfiguration) -> InflationResult {
        let presentMinor = Decimal(max(0, configuration.presentAmount.minorUnits))
        let years = max(0, configuration.years)
        let inflationRate = max(0, configuration.annualInflationPercent) / 100
        let nominalRate = max(0, configuration.nominalReturnPercent) / 100
        let currency = configuration.presentAmount.currencyCode

        let inflationFactor = CompoundInterestCalculator.decimalPower(Decimal(1) + inflationRate, exponent: years)
        let nominalFactor = CompoundInterestCalculator.decimalPower(Decimal(1) + nominalRate, exponent: years)

        let futureBasketMinor = MoneyRoundingPolicy.halfUp.round(presentMinor * inflationFactor)
        let futureBasketCost = Money(minorUnits: futureBasketMinor, currencyCode: currency)

        let purchasingPowerMinor = inflationFactor > 0
            ? MoneyRoundingPolicy.halfUp.round(presentMinor / inflationFactor)
            : configuration.presentAmount.minorUnits
        let purchasingPower = Money(minorUnits: purchasingPowerMinor, currencyCode: currency)

        let nominalGrownMinor = MoneyRoundingPolicy.halfUp.round(presentMinor * nominalFactor)
        let nominalGrown = Money(minorUnits: nominalGrownMinor, currencyCode: currency)

        let realGrownMinor = inflationFactor > 0
            ? MoneyRoundingPolicy.halfUp.round((presentMinor * nominalFactor) / inflationFactor)
            : nominalGrownMinor
        let realGrown = Money(minorUnits: realGrownMinor, currencyCode: currency)

        // Real Annual Return = (1 + nominal) / (1 + inflation) - 1
        let realAnnualReturnDecimal = (Decimal(1) + nominalRate) / (Decimal(1) + inflationRate) - Decimal(1)
        let realAnnualReturnPercent = realAnnualReturnDecimal * Decimal(100)

        return InflationResult(
            presentAmount: configuration.presentAmount,
            futureBasketCost: futureBasketCost,
            purchasingPowerInTodayMoney: purchasingPower,
            nominalGrownAmount: nominalGrown,
            realGrownAmount: realGrown,
            realAnnualReturnPercent: realAnnualReturnPercent,
            losesPurchasingPower: realAnnualReturnDecimal < 0
        )
    }
}

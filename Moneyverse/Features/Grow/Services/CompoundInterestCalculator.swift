import Foundation

/// High-precision Simple and Compound interest calculator.
///
/// Uses `Decimal` for intermediate rate/power calculations and applies `MoneyRoundingPolicy.halfUp`
/// when converting back to integer paise.
public struct CompoundInterestCalculator: Sendable {
    public init() {}

    public func compare(configuration: InterestConfiguration) -> InterestComparisonResult {
        let principalMinor = Decimal(max(0, configuration.principal.minorUnits))
        let years = max(0, configuration.years)
        let rateDecimal = max(0, configuration.annualRatePercent) / 100
        let currency = configuration.principal.currencyCode

        guard years > 0, rateDecimal > 0, principalMinor > 0 else {
            return InterestComparisonResult(
                simpleFinalBalance: configuration.principal,
                simpleInterestEarned: Money(minorUnits: 0, currencyCode: currency),
                compoundFinalBalance: configuration.principal,
                compoundInterestEarned: Money(minorUnits: 0, currencyCode: currency),
                differenceInBalance: Money(minorUnits: 0, currencyCode: currency),
                differenceInInterest: Money(minorUnits: 0, currencyCode: currency),
                effectiveAnnualRatePercent: 0
            )
        }

        // Simple interest: A = P * (1 + r * t)
        let simpleFactor = Decimal(1) + rateDecimal * Decimal(years)
        let simpleMinor = MoneyRoundingPolicy.halfUp.round(principalMinor * simpleFactor)
        let simpleFinal = Money(minorUnits: simpleMinor, currencyCode: currency)
        let simpleInterest = simpleFinal - configuration.principal

        // Compound interest: A = P * (1 + r/m)^(m*t)
        let m = configuration.compoundingFrequency.periodsPerYear
        let periodicRate = rateDecimal / Decimal(m)
        let totalPeriods = m * years
        let compoundFactor = Self.decimalPower(Decimal(1) + periodicRate, exponent: totalPeriods)
        let compoundMinor = MoneyRoundingPolicy.halfUp.round(principalMinor * compoundFactor)
        let compoundFinal = Money(minorUnits: compoundMinor, currencyCode: currency)
        let compoundInterest = compoundFinal - configuration.principal

        // Effective Annual Rate: (1 + r/m)^m - 1
        let effectiveFactor = Self.decimalPower(Decimal(1) + periodicRate, exponent: m) - Decimal(1)
        let effectivePercent = effectiveFactor * Decimal(100)

        return InterestComparisonResult(
            simpleFinalBalance: simpleFinal,
            simpleInterestEarned: simpleInterest,
            compoundFinalBalance: compoundFinal,
            compoundInterestEarned: compoundInterest,
            differenceInBalance: compoundFinal - simpleFinal,
            differenceInInterest: compoundInterest - simpleInterest,
            effectiveAnnualRatePercent: effectivePercent
        )
    }

    public static func decimalPower(_ base: Decimal, exponent: Int) -> Decimal {
        guard exponent > 0 else { return 1 }
        // Use fast exponentiation for integer exponents up to moderate size;
        // fallback to Double pow only for extreme exponents (e.g., daily for 30+ yrs = 10,950).
        if exponent <= 400 {
            var result: Decimal = 1
            var current = base
            var exp = exponent
            while exp > 0 {
                if exp & 1 == 1 {
                    result *= current
                }
                exp >>= 1
                if exp > 0 {
                    current *= current
                }
            }
            return result
        } else {
            let baseDouble = NSDecimalNumber(decimal: base).doubleValue
            let powered = pow(baseDouble, Double(exponent))
            guard powered.isFinite else { return base }
            return Decimal(powered)
        }
    }
}

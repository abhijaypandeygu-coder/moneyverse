import Foundation

/// Projects lump-sum and periodic contribution growth over time, including nominal
/// and inflation-adjusted real trajectories.
public struct InvestmentProjectionService: Sendable {
    public init() {}

    public func project(
        configuration: ContributionConfiguration,
        scenarioLabel: String = "Projection"
    ) -> InvestmentProjection {
        let initialMinor = max(0, configuration.initialInvestment.minorUnits)
        let contributionMinor = max(0, configuration.periodicContribution.minorUnits)
        let years = max(0, configuration.years)
        let currency = configuration.initialInvestment.currencyCode

        let nominalAnnualRate = max(0, configuration.illustrativeAnnualReturnPercent) / 100
        let inflationAnnualRate = max(0, configuration.annualInflationPercent) / 100

        // Effective annual rate from compounding frequency: (1 + r/m)^m - 1
        let compPeriods = configuration.compoundingFrequency.periodsPerYear
        let effectiveAnnualFactor = nominalAnnualRate > 0
            ? CompoundInterestCalculator.decimalPower(
                Decimal(1) + nominalAnnualRate / Decimal(compPeriods),
                exponent: compPeriods
            ) - Decimal(1)
            : Decimal(0)

        let contribPerYear = configuration.contributionFrequency.periodsPerYear
        // Convert effective annual rate to periodic contribution rate: (1 + EAR)^(1/k) - 1
        let periodicRateDouble: Double = {
            guard effectiveAnnualFactor > 0 else { return 0 }
            let earDouble = NSDecimalNumber(decimal: effectiveAnnualFactor).doubleValue
            return pow(1.0 + earDouble, 1.0 / Double(contribPerYear)) - 1.0
        }()
        let periodicRate = Decimal(periodicRateDouble)

        var dataPoints: [GrowthDataPoint] = []
        let initialMoney = Money(minorUnits: initialMinor, currencyCode: currency)
        dataPoints.append(
            GrowthDataPoint(
                year: 0,
                principal: initialMoney,
                totalContributions: .zeroINR,
                interestEarned: .zeroINR,
                nominalBalance: initialMoney,
                realBalance: initialMoney,
                scenarioLabel: scenarioLabel
            )
        )

        for year in 1...max(1, years) where years > 0 {
            let totalContribPeriods = year * contribPerYear
            let totalContributionsMinor = contributionMinor * Int64(totalContribPeriods)

            // Future value of initial lump sum
            let lumpSumFactor = CompoundInterestCalculator.decimalPower(
                Decimal(1) + effectiveAnnualFactor,
                exponent: year
            )
            let fvPrincipal = Decimal(initialMinor) * lumpSumFactor

            // Future value of periodic contributions
            let fvContributions: Decimal
            if contributionMinor == 0 {
                fvContributions = 0
            } else if periodicRate == 0 {
                fvContributions = Decimal(totalContributionsMinor)
            } else {
                let compoundFactor = CompoundInterestCalculator.decimalPower(
                    Decimal(1) + periodicRate,
                    exponent: totalContribPeriods
                )
                let ordinaryAnnuity = Decimal(contributionMinor) * ((compoundFactor - Decimal(1)) / periodicRate)
                if configuration.contributionTiming == .beginningOfPeriod {
                    fvContributions = ordinaryAnnuity * (Decimal(1) + periodicRate)
                } else {
                    fvContributions = ordinaryAnnuity
                }
            }

            let nominalTotalMinor = MoneyRoundingPolicy.halfUp.round(fvPrincipal + fvContributions)
            let inflationFactor = CompoundInterestCalculator.decimalPower(
                Decimal(1) + inflationAnnualRate,
                exponent: year
            )
            let realTotalMinor = inflationFactor > 0
                ? MoneyRoundingPolicy.halfUp.round((fvPrincipal + fvContributions) / inflationFactor)
                : nominalTotalMinor

            let totalPutIn = initialMinor + totalContributionsMinor
            let interestMinor = max(0, nominalTotalMinor - totalPutIn)

            dataPoints.append(
                GrowthDataPoint(
                    year: year,
                    principal: initialMoney,
                    totalContributions: Money(minorUnits: totalContributionsMinor, currencyCode: currency),
                    interestEarned: Money(minorUnits: interestMinor, currencyCode: currency),
                    nominalBalance: Money(minorUnits: nominalTotalMinor, currencyCode: currency),
                    realBalance: Money(minorUnits: realTotalMinor, currencyCode: currency),
                    scenarioLabel: scenarioLabel
                )
            )
        }

        let finalPoint = dataPoints.last ?? dataPoints[0]
        let milestoneYears: Set<Int> = [1, 3, 5, 10, 15, 20, 30]
        let milestones = dataPoints.filter { milestoneYears.contains($0.year) && $0.year <= years }

        let summary = "Illustrative projection — not a guaranteed return. Assumes \(configuration.illustrativeAnnualReturnPercent)% nominal annual rate (\(configuration.compoundingFrequency.rawValue) compounding), \(configuration.contributionFrequency.rawValue.lowercased()) contributions (\(configuration.contributionTiming.rawValue.lowercased())), \(configuration.annualInflationPercent)% inflation, excluding fees and taxes."

        return InvestmentProjection(
            startingBalance: initialMoney,
            totalContributions: finalPoint.totalContributions,
            totalGrowthEarned: finalPoint.interestEarned,
            finalNominalBalance: finalPoint.nominalBalance,
            finalRealBalance: finalPoint.realBalance,
            dataPoints: dataPoints,
            milestonePoints: milestones,
            assumptionsSummary: summary
        )
    }
}

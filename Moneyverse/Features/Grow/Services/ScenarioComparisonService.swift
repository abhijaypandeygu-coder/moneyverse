import Foundation

/// Compares two `GrowthScenario` configurations under consistent calculation conventions.
public struct ScenarioComparisonService: Sendable {
    private let projectionService: InvestmentProjectionService

    public init(projectionService: InvestmentProjectionService = InvestmentProjectionService()) {
        self.projectionService = projectionService
    }

    public func compare(scenarioA: GrowthScenario, scenarioB: GrowthScenario) -> GrowthComparison {
        let projA = projectionService.project(configuration: scenarioA.configuration, scenarioLabel: scenarioA.name)
        let projB = projectionService.project(configuration: scenarioB.configuration, scenarioLabel: scenarioB.name)

        var diffs: [String] = []
        let cfgA = scenarioA.configuration
        let cfgB = scenarioB.configuration

        if cfgA.initialInvestment != cfgB.initialInvestment { diffs.append("Initial Amount") }
        if cfgA.periodicContribution != cfgB.periodicContribution { diffs.append("Periodic Contribution") }
        if cfgA.contributionFrequency != cfgB.contributionFrequency { diffs.append("Contribution Frequency") }
        if cfgA.contributionTiming != cfgB.contributionTiming { diffs.append("Contribution Timing") }
        if cfgA.years != cfgB.years { diffs.append("Duration") }
        if cfgA.illustrativeAnnualReturnPercent != cfgB.illustrativeAnnualReturnPercent { diffs.append("Assumed Annual Rate") }
        if cfgA.annualInflationPercent != cfgB.annualInflationPercent { diffs.append("Inflation Assumption") }

        return GrowthComparison(
            scenarioA: scenarioA,
            scenarioB: scenarioB,
            projectionA: projA,
            projectionB: projB,
            nominalDifference: projB.finalNominalBalance - projA.finalNominalBalance,
            realDifference: projB.finalRealBalance - projA.finalRealBalance,
            differingParameters: diffs
        )
    }
}

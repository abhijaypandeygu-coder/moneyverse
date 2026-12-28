import Foundation
import Observation

/// Coordinates Compound Interest, Investment Timeline, and Inflation simulators.
@MainActor
@Observable
public final class GrowthSimulationViewModel {
    public var interestConfig: InterestConfiguration {
        didSet { interestResult = interestCalculator.compare(configuration: interestConfig) }
    }
    public private(set) var interestResult: InterestComparisonResult

    public var timelineConfig: ContributionConfiguration {
        didSet { timelineProjection = projectionService.project(configuration: timelineConfig, scenarioLabel: "Timeline") }
    }
    public private(set) var timelineProjection: InvestmentProjection

    public var inflationConfig: InflationConfiguration {
        didSet { inflationResult = inflationService.evaluate(configuration: inflationConfig) }
    }
    public private(set) var inflationResult: InflationResult

    private let interestCalculator: CompoundInterestCalculator
    private let projectionService: InvestmentProjectionService
    private let inflationService: InflationCalculationService

    public init(
        interestConfig: InterestConfiguration = InterestConfiguration(),
        timelineConfig: ContributionConfiguration = ContributionConfiguration(),
        inflationConfig: InflationConfiguration = InflationConfiguration(),
        interestCalculator: CompoundInterestCalculator = CompoundInterestCalculator(),
        projectionService: InvestmentProjectionService = InvestmentProjectionService(),
        inflationService: InflationCalculationService = InflationCalculationService()
    ) {
        self.interestCalculator = interestCalculator
        self.projectionService = projectionService
        self.inflationService = inflationService

        self.interestConfig = interestConfig
        self.timelineConfig = timelineConfig
        self.inflationConfig = inflationConfig

        self.interestResult = interestCalculator.compare(configuration: interestConfig)
        self.timelineProjection = projectionService.project(configuration: timelineConfig, scenarioLabel: "Timeline")
        self.inflationResult = inflationService.evaluate(configuration: inflationConfig)
    }
}

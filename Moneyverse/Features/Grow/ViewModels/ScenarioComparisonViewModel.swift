import Foundation
import Observation

/// Coordinates side-by-side Scenario A vs Scenario B growth comparisons.
@MainActor
@Observable
public final class ScenarioComparisonViewModel {
    public var scenarioA: GrowthScenario {
        didSet { comparison = comparisonService.compare(scenarioA: scenarioA, scenarioB: scenarioB) }
    }
    public var scenarioB: GrowthScenario {
        didSet { comparison = comparisonService.compare(scenarioA: scenarioA, scenarioB: scenarioB) }
    }
    public private(set) var comparison: GrowthComparison

    private let comparisonService: ScenarioComparisonService

    public init(
        scenarioA: GrowthScenario = GrowthPresets.defaultScenarioA,
        scenarioB: GrowthScenario = GrowthPresets.defaultScenarioB,
        comparisonService: ScenarioComparisonService = ScenarioComparisonService()
    ) {
        self.comparisonService = comparisonService
        self.scenarioA = scenarioA
        self.scenarioB = scenarioB
        self.comparison = comparisonService.compare(scenarioA: scenarioA, scenarioB: scenarioB)
    }
}

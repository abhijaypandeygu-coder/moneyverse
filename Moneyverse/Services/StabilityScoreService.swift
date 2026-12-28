import Foundation

/// Facade delegating Module 3 stability scoring directly to Module 4's `StabilityEngine`.
public struct StabilityScoreService: Sendable {
    private let engine: StabilityEngine

    public var thresholds: StabilityThresholds { engine.thresholds }

    public init(thresholds: StabilityThresholds = .default) {
        self.engine = StabilityEngine(thresholds: thresholds)
    }

    public func evaluate(
        state: FinancialState,
        scenarioProgress: ScenarioProgress,
        history: [Int] = [],
        configuration: SimulationConfiguration = .default
    ) -> FinancialStability {
        engine.evaluate(
            state: state,
            scenarioProgress: scenarioProgress,
            history: history,
            configuration: configuration
        )
    }
}

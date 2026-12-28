import Foundation

/// Repository providing SURVIVE scenarios and registering their decisions/events
/// with Module 4's `FinancialStateService`.
@MainActor
public final class SurviveScenarioRepository {
    public init() {}

    public func loadPrimaryScenario() -> SurviveScenario {
        SurviveScenarioData.firstTenThousand
    }

    public func registerScenario(
        _ scenario: SurviveScenario,
        with service: FinancialStateService
    ) {
        for decision in scenario.essentialDecisions {
            service.decisionEngine.register(decision)
        }
        service.decisionEngine.register(scenario.discretionaryDecision)
        service.eventEngine.register(scenario.emergencyEvent)
    }
}

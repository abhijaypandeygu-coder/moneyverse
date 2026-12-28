import Foundation

/// Evaluates and updates goal and milestone progress from the active simulation state.
public struct GoalTrackingService: Sendable {
    public init() {}

    public func evaluateGoals(
        _ goals: [FinancialGoal],
        state: FinancialState,
        worldProgress: [WorldProgress],
        scenarioProgress: ScenarioProgress
    ) -> [FinancialGoal] {
        goals.map { goal in
            var updated = goal
            switch goal.id {
            case "goal.first_savings", "goal.emergency_reserve":
                updated.currentValue = max(0, state.savings.minorUnits)
            case "goal.survive_intro":
                let surviveCompleted = worldProgress.first(where: { $0.world == .survive })?.completedScenarios ?? 0
                updated.currentValue = Int64(surviveCompleted)
            case "goal.detect_scam":
                let detectCompleted = worldProgress.first(where: { $0.world == .detect })?.completedScenarios ?? 0
                updated.currentValue = Int64(detectCompleted)
            case "goal.five_decisions":
                updated.currentValue = Int64(scenarioProgress.decisionsMade)
            case "goal.ripple_comparison":
                let rippleCompleted = worldProgress.first(where: { $0.world == .ripple })?.completedScenarios ?? 0
                updated.currentValue = Int64(rippleCompleted)
            default:
                break
            }
            return updated
        }
    }

    public func evaluateMilestones(
        _ milestones: [FinancialMilestone],
        state: FinancialState,
        worldProgress: [WorldProgress],
        scenarioProgress: ScenarioProgress,
        configuration: SimulationConfiguration = .default,
        date: Date = Date()
    ) -> [FinancialMilestone] {
        milestones.map { milestone in
            var updated = milestone
            let shouldComplete: Bool
            switch milestone.id {
            case "milestone.first_thousand_saved":
                shouldComplete = state.savings.minorUnits >= 1_000_00
            case "milestone.emergency_reserve":
                shouldComplete = state.savings.minorUnits >= configuration.emergencyReserveTarget.minorUnits
            case "milestone.first_scenario":
                shouldComplete = scenarioProgress.scenariosCompleted >= 1
            case "milestone.first_scam":
                shouldComplete = (worldProgress.first(where: { $0.world == .detect })?.completedScenarios ?? 0) >= 1
            case "milestone.first_world":
                shouldComplete = worldProgress.contains(where: { $0.status == .completed })
            case "milestone.five_decisions":
                shouldComplete = scenarioProgress.decisionsMade >= 5
            case "milestone.first_ripple":
                shouldComplete = (worldProgress.first(where: { $0.world == .ripple })?.completedScenarios ?? 0) >= 1
            default:
                shouldComplete = milestone.isCompleted
            }

            if shouldComplete && !updated.isCompleted {
                updated.isCompleted = true
                updated.completedAt = date
            }
            return updated
        }
    }
}

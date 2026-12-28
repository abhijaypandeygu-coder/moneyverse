import Foundation

/// Calculates overall journey progression from actual completed scenarios and milestones.
public struct ProgressTrackingService: Sendable {
    public init() {}

    public func calculateJourneyProgress(
        worldProgress: [WorldProgress],
        scenarioProgress: ScenarioProgress,
        milestones: [FinancialMilestone]
    ) -> JourneyProgress {
        let totalWorldScenarios = worldProgress.reduce(0) { $0 + $1.totalScenarios }
        let completedWorldScenarios = worldProgress.reduce(0) { $0 + $1.completedScenarios }
        let completedMilestones = milestones.filter(\.isCompleted).count

        let totalObjectives = totalWorldScenarios + milestones.count
        let completedObjectives = completedWorldScenarios + completedMilestones

        return JourneyProgress(
            worldProgress: worldProgress,
            scenarioProgress: scenarioProgress,
            completedObjectives: completedObjectives,
            totalObjectives: totalObjectives,
            completedMilestonesCount: completedMilestones,
            totalMilestonesCount: milestones.count
        )
    }
}

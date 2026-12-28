import Foundation

/// Aggregated overall journey progression derived from actual completed objectives.
public struct JourneyProgress: Equatable, Sendable {
    public let worldProgress: [WorldProgress]
    public let scenarioProgress: ScenarioProgress
    public let completedObjectives: Int
    public let totalObjectives: Int
    public let overallProgress: Double
    public let completedMilestonesCount: Int
    public let totalMilestonesCount: Int

    public init(
        worldProgress: [WorldProgress],
        scenarioProgress: ScenarioProgress,
        completedObjectives: Int,
        totalObjectives: Int,
        completedMilestonesCount: Int,
        totalMilestonesCount: Int
    ) {
        self.worldProgress = worldProgress
        self.scenarioProgress = scenarioProgress
        self.completedObjectives = max(0, completedObjectives)
        self.totalObjectives = max(0, totalObjectives)
        self.overallProgress = totalObjectives > 0
            ? min(max(0.0, Double(completedObjectives) / Double(totalObjectives)), 1.0)
            : 0.0
        self.completedMilestonesCount = max(0, completedMilestonesCount)
        self.totalMilestonesCount = max(0, totalMilestonesCount)
    }
}

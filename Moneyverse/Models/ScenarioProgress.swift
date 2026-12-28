import Foundation

/// Tracks scenario and decision counts across the simulation.
public struct ScenarioProgress: Codable, Equatable, Sendable {
    public var scenariosStarted: Int
    public var scenariosCompleted: Int
    public var availableScenarios: Int
    public var activeScenarioTitle: String?
    public var decisionsMade: Int
    public var decisionsReviewed: Int
    public var decisionsAwaiting: Int
    public var correctlyIdentifiedDecisions: Int

    public init(
        scenariosStarted: Int = 0,
        scenariosCompleted: Int = 0,
        availableScenarios: Int = 12,
        activeScenarioTitle: String? = nil,
        decisionsMade: Int = 0,
        decisionsReviewed: Int = 0,
        decisionsAwaiting: Int = 0,
        correctlyIdentifiedDecisions: Int = 0
    ) {
        self.scenariosStarted = max(0, scenariosStarted)
        self.scenariosCompleted = max(0, scenariosCompleted)
        self.availableScenarios = max(0, availableScenarios)
        self.activeScenarioTitle = activeScenarioTitle
        self.decisionsMade = max(0, decisionsMade)
        self.decisionsReviewed = max(0, decisionsReviewed)
        self.decisionsAwaiting = max(0, decisionsAwaiting)
        self.correctlyIdentifiedDecisions = max(0, correctlyIdentifiedDecisions)
    }
}

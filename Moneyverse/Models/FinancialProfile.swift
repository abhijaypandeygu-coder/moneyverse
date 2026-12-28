import Foundation

public enum JourneyStatus: String, Codable, Equatable, Sendable {
    case beginning = "Beginning Journey"
    case exploring = "Exploring Worlds"
    case advancing = "Building Momentum"
    case mastered = "Universe Mastered"
}

/// Contextual insight generated strictly from real simulation events (never fabricated).
public struct FinancialInsight: Identifiable, Codable, Equatable, Sendable {
    public enum Sentiment: String, Codable, Equatable, Sendable {
        case neutral
        case positive
        case risk
    }

    public let id: String
    public let category: String
    public let title: String
    public let explanation: String
    public let sentiment: Sentiment
    public let createdAt: Date

    public init(
        id: String,
        category: String,
        title: String,
        explanation: String,
        sentiment: Sentiment,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.category = category
        self.title = title
        self.explanation = explanation
        self.sentiment = sentiment
        self.createdAt = createdAt
    }
}

/// Persistent simulated financial identity and state container for MONEYVERSE.
public struct FinancialProfile: Identifiable, Codable, Equatable, Sendable {
    public let profileID: UUID
    public var displayName: String
    public var avatarSystemImage: String
    public let createdAt: Date
    public var updatedAt: Date
    public var simulationLevel: Int
    public var currentStage: SimulationStage
    public var financialState: FinancialState
    public var worldProgress: [WorldProgress]
    public var scenarioProgress: ScenarioProgress
    public var goals: [FinancialGoal]
    public var milestones: [FinancialMilestone]
    public var stabilityHistory: [Int]
    public var insights: [FinancialInsight]

    public var id: UUID { profileID }

    public var journeyStatus: JourneyStatus {
        let completedWorlds = worldProgress.filter { $0.status == .completed }.count
        if completedWorlds == WorldIdentifier.allCases.count {
            return .mastered
        }
        if completedWorlds >= 1 || scenarioProgress.decisionsMade >= 5 {
            return .advancing
        }
        if scenarioProgress.decisionsMade > 0 || scenarioProgress.scenariosStarted > 0 {
            return .exploring
        }
        return .beginning
    }

    public init(
        profileID: UUID = UUID(),
        displayName: String = "Explorer #01",
        avatarSystemImage: String = "person.crop.circle.badge.checkmark",
        createdAt: Date = Date(),
        updatedAt: Date? = nil,
        simulationLevel: Int = 1,
        currentStage: SimulationStage = .dashboard,
        financialState: FinancialState,
        worldProgress: [WorldProgress] = WorldProgress.initialWorlds(),
        scenarioProgress: ScenarioProgress = ScenarioProgress(),
        goals: [FinancialGoal] = FinancialGoal.defaultGoals(),
        milestones: [FinancialMilestone] = FinancialMilestone.defaultMilestones(),
        stabilityHistory: [Int] = [],
        insights: [FinancialInsight] = []
    ) {
        self.profileID = profileID
        self.displayName = displayName
        self.avatarSystemImage = avatarSystemImage
        self.createdAt = createdAt
        self.updatedAt = updatedAt ?? createdAt
        self.simulationLevel = max(1, simulationLevel)
        self.currentStage = currentStage
        self.financialState = financialState
        self.worldProgress = worldProgress
        self.scenarioProgress = scenarioProgress
        self.goals = goals
        self.milestones = milestones
        self.stabilityHistory = stabilityHistory
        self.insights = insights
    }

    public static func initial(
        configuration: SimulationConfiguration = .default,
        date: Date = Date()
    ) -> FinancialProfile {
        FinancialProfile(
            createdAt: date,
            updatedAt: date,
            financialState: .initial(from: configuration, date: date),
            goals: FinancialGoal.defaultGoals(configuration: configuration)
        )
    }
}

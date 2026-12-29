import Foundation

/// Identifies each of the four interconnected MONEYVERSE worlds.
public enum WorldIdentifier: String, Codable, Equatable, Hashable, CaseIterable, Identifiable, Sendable {
    case survive
    case detect
    case grow
    case ripple

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .survive: return "SURVIVE"
        case .detect: return "DETECT"
        case .grow: return "GROW"
        case .ripple: return "RIPPLE"
        }
    }

    public var themeTitle: String {
        switch self {
        case .survive: return "Financial survival"
        case .detect: return "Financial awareness"
        case .grow: return "Financial growth"
        case .ripple: return "Financial consequences"
        }
    }

    public var description: String {
        switch self {
        case .survive:
            return "Learn to manage money, prioritize expenses and prepare for unexpected events."
        case .detect:
            return "Investigate suspicious messages and recognize financial scams."
        case .grow:
            return "Explore savings, compound interest and inflation."
        case .ripple:
            return "Discover how today's decisions shape tomorrow's financial future."
        }
    }

    public var route: AppRoute {
        switch self {
        case .survive: return .worldSurvive
        case .detect: return .worldDetect
        case .grow: return .worldGrow
        case .ripple: return .worldRipple
        }
    }

    public var systemImage: String {
        route.systemImage
    }
}

public enum WorldCompletionStatus: String, Codable, Equatable, Sendable {
    case notStarted = "Not Started"
    case inProgress = "In Progress"
    case completed = "Completed"
}

/// Tracks independent progression within a single MONEYVERSE world.
public struct WorldProgress: Identifiable, Codable, Equatable, Sendable {
    public let world: WorldIdentifier
    public var completedScenarios: Int
    public var totalScenarios: Int
    public var decisionsMade: Int

    public var id: WorldIdentifier { world }

    public init(
        world: WorldIdentifier,
        completedScenarios: Int = 0,
        totalScenarios: Int = 3,
        decisionsMade: Int = 0
    ) {
        self.world = world
        self.totalScenarios = max(1, totalScenarios)
        self.completedScenarios = min(max(0, completedScenarios), max(1, totalScenarios))
        self.decisionsMade = max(0, decisionsMade)
    }

    public var status: WorldCompletionStatus {
        if completedScenarios >= totalScenarios {
            return .completed
        }
        if completedScenarios > 0 || decisionsMade > 0 {
            return .inProgress
        }
        return .notStarted
    }

    public var completionFraction: Double {
        Double(completedScenarios) / Double(totalScenarios)
    }

    public static func initialWorlds() -> [WorldProgress] {
        [WorldIdentifier.detect, .grow, .ripple].map {
            WorldProgress(world: $0, completedScenarios: 0, totalScenarios: 3, decisionsMade: 0)
        }
    }
}

import Foundation

public struct PerformanceIndicator: Identifiable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let weightPercent: Int
    public let score: Int?
    public let explanation: String

    public var isAvailable: Bool { score != nil }

    public init(
        id: String,
        title: String,
        weightPercent: Int,
        score: Int?,
        explanation: String
    ) {
        self.id = id
        self.title = title
        self.weightPercent = weightPercent
        self.score = score.map { min(max(0, $0), 100) }
        self.explanation = explanation
    }
}

/// Unified evaluated score model for Stability, Awareness, and Planning.
/// Uses `score: Int?` so missing evidence is represented honestly as unavailable rather than 0.
public struct EvaluatedScore: Equatable, Sendable {
    public let title: String
    public let score: Int?
    public let previousScore: Int?
    public let classification: String
    public let indicators: [PerformanceIndicator]
    public let strongestFactor: String?
    public let weakestFactor: String?
    public let summaryExplanation: String
    public let unavailableReason: String?

    public var isAvailable: Bool { score != nil }

    public var delta: Int? {
        guard let score, let previousScore else { return nil }
        return score - previousScore
    }
}

public struct PerformanceEvidence: Identifiable, Equatable, Sendable {
    public let id: String
    public let sourceModule: String
    public let title: String
    public let detail: String
    public let isPositive: Bool

    public init(id: String, sourceModule: String, title: String, detail: String, isPositive: Bool) {
        self.id = id
        self.sourceModule = sourceModule
        self.title = title
        self.detail = detail
        self.isPositive = isPositive
    }
}

public enum AchievementCategory: String, Codable, Equatable, CaseIterable, Identifiable, Sendable {
    case financial = "Financial"
    case awareness = "Awareness"
    case planning = "Planning"
    case learning = "Learning"
    case worldCompletion = "Worlds"

    public var id: String { rawValue }
}

public enum AchievementStatus: String, Codable, Equatable, Sendable {
    case locked = "Locked"
    case inProgress = "In Progress"
    case unlocked = "Unlocked"
}

public struct AchievementDefinition: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let description: String
    public let category: AchievementCategory
    public let systemImage: String
    public let targetCount: Int
    public let relatedModule: String

    public init(
        id: String,
        title: String,
        description: String,
        category: AchievementCategory,
        systemImage: String,
        targetCount: Int = 1,
        relatedModule: String
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.category = category
        self.systemImage = systemImage
        self.targetCount = max(1, targetCount)
        self.relatedModule = relatedModule
    }
}

public struct AchievementState: Identifiable, Equatable, Sendable {
    public let definition: AchievementDefinition
    public let status: AchievementStatus
    public let currentCount: Int
    public let unlockedAt: Date?

    public var id: String { definition.id }

    public var progressFraction: Double {
        min(max(0.0, Double(currentCount) / Double(definition.targetCount)), 1.0)
    }
}

public struct MilestoneEvent: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let description: String
    public let category: String
    public let relatedModule: String
    public let timestamp: Date

    public init(
        id: String,
        title: String,
        description: String,
        category: String,
        relatedModule: String,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.category = category
        self.relatedModule = relatedModule
        self.timestamp = timestamp
    }
}

public struct ModuleEvaluationProgress: Identifiable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let systemImage: String
    public let completedCount: Int
    public let totalCount: Int
    public let status: WorldCompletionStatus

    public var completionFraction: Double {
        guard totalCount > 0 else { return 0 }
        return min(max(0.0, Double(completedCount) / Double(totalCount)), 1.0)
    }
}

public struct FinalEvaluationReport: Equatable, Sendable {
    public let overallIndex: Int?
    public let isComplete: Bool
    public let missingDimensions: [String]
    public let stability: EvaluatedScore
    public let awareness: EvaluatedScore
    public let planning: EvaluatedScore
    public let strengths: [PerformanceEvidence]
    public let improvements: [PerformanceEvidence]
    public let recommendedNextSteps: [String]
    public let moduleProgress: [ModuleEvaluationProgress]
    public let unlockedAchievementsCount: Int
    public let totalAchievementsCount: Int
    public let reflectionStatement: String
    public let generatedAt: Date
}

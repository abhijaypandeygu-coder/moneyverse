import Foundation

/// Configurable thresholds for the 0-100 Financial Stability Score.
public struct StabilityThresholds: Codable, Equatable, Sendable {
    public let stableMinimum: Int
    public let balancedMinimum: Int
    public let vulnerableMinimum: Int

    public init(
        stableMinimum: Int = 80,
        balancedMinimum: Int = 60,
        vulnerableMinimum: Int = 40
    ) {
        self.stableMinimum = stableMinimum
        self.balancedMinimum = balancedMinimum
        self.vulnerableMinimum = vulnerableMinimum
    }

    public static let `default` = StabilityThresholds()

    public func category(for score: Int) -> StabilityCategory {
        let clamped = min(max(0, score), 100)
        if clamped >= stableMinimum { return .stable }
        if clamped >= balancedMinimum { return .balanced }
        if clamped >= vulnerableMinimum { return .vulnerable }
        return .critical
    }
}

public enum StabilityCategory: String, Codable, Equatable, Sendable {
    case stable = "Stable"
    case balanced = "Balanced"
    case vulnerable = "Vulnerable"
    case critical = "Critical"

    public var summaryDescription: String {
        switch self {
        case .stable:
            return "Strong liquidity, healthy savings buffer, and low debt exposure."
        case .balanced:
            return "Solid baseline stability with room to strengthen emergency reserves."
        case .vulnerable:
            return "Limited buffer against unexpected expenses or rising obligations."
        case .critical:
            return "High financial strain; prioritize liquidity and debt reduction."
        }
    }
}

public enum StabilityTrend: String, Codable, Equatable, Sendable {
    case initial = "Initial Baseline"
    case improving = "Improving"
    case stable = "Steady"
    case declining = "Declining"
}

public struct StabilityFactor: Identifiable, Codable, Equatable, Sendable {
    public enum Impact: String, Codable, Equatable, Sendable {
        case positive
        case negative
        case neutral
    }

    public let id: String
    public let title: String
    public let impact: Impact
    public let detail: String

    public init(id: String, title: String, impact: Impact, detail: String) {
        self.id = id
        self.title = title
        self.impact = impact
        self.detail = detail
    }
}

/// Complete stability evaluation and educational explanation produced by `StabilityScoreService`.
public struct FinancialStability: Equatable, Sendable {
    public let score: Int
    public let previousScore: Int?
    public let category: StabilityCategory
    public let trend: StabilityTrend
    public let history: [Int]
    public let positiveFactors: [StabilityFactor]
    public let negativeFactors: [StabilityFactor]
    public let recommendations: [String]

    public var scoreDelta: Int? {
        guard let previousScore else { return nil }
        return score - previousScore
    }

    public init(
        score: Int,
        previousScore: Int?,
        category: StabilityCategory,
        trend: StabilityTrend,
        history: [Int],
        positiveFactors: [StabilityFactor],
        negativeFactors: [StabilityFactor],
        recommendations: [String]
    ) {
        self.score = score
        self.previousScore = previousScore
        self.category = category
        self.trend = trend
        self.history = history
        self.positiveFactors = positiveFactors
        self.negativeFactors = negativeFactors
        self.recommendations = recommendations
    }
}

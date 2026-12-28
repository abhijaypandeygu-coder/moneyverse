import Foundation

public enum AwarenessTier: String, Codable, Equatable, Sendable {
    case highlyAlert = "Highly Alert"
    case strongAwareness = "Strong Awareness"
    case developingAwareness = "Developing Awareness"
    case needsImprovement = "Needs Improvement"
    case highLearningOpportunity = "High Learning Opportunity"

    public static func tier(for score: Int) -> AwarenessTier {
        let clamped = min(max(0, score), 100)
        switch clamped {
        case 90...100: return .highlyAlert
        case 75...89: return .strongAwareness
        case 60...74: return .developingAwareness
        case 40...59: return .needsImprovement
        default: return .highLearningOpportunity
        }
    }
}

/// Configurable 100-point educational awareness score:
/// Detection Accuracy (35) + Evidence Selection (25) + Decision Quality (30) + Learning Feedback (10).
public struct AwarenessScore: Codable, Equatable, Sendable {
    public let overall: Int
    public let detectionAccuracy: Int
    public let evidenceSelection: Int
    public let decisionQuality: Int
    public let learningFeedback: Int
    public let strongestArea: String
    public let improvementArea: String
    public let tier: AwarenessTier

    public init(
        detectionAccuracy: Int,
        evidenceSelection: Int,
        decisionQuality: Int,
        learningFeedback: Int
    ) {
        let clampedDetection = min(max(0, detectionAccuracy), 35)
        let clampedEvidence = min(max(0, evidenceSelection), 25)
        let clampedDecision = min(max(0, decisionQuality), 30)
        let clampedLearning = min(max(0, learningFeedback), 10)

        self.detectionAccuracy = clampedDetection
        self.evidenceSelection = clampedEvidence
        self.decisionQuality = clampedDecision
        self.learningFeedback = clampedLearning
        self.overall = min(100, clampedDetection + clampedEvidence + clampedDecision + clampedLearning)
        self.tier = AwarenessTier.tier(for: self.overall)

        let ratios: [(String, Double)] = [
            ("Scam Classification", Double(clampedDetection) / 35.0),
            ("Evidence Investigation", Double(clampedEvidence) / 25.0),
            ("Safe Decision-Making", Double(clampedDecision) / 30.0)
        ]
        self.strongestArea = ratios.max(by: { $0.1 < $1.1 })?.0 ?? "Evidence Investigation"
        self.improvementArea = ratios.min(by: { $0.1 < $1.1 })?.0 ?? "Safe Decision-Making"
    }
}

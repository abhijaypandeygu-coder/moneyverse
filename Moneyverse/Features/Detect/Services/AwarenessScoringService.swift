import Foundation

/// Transparent 100-point educational awareness scoring model:
/// Detection Accuracy (35) + Evidence Selection (25) + Decision Quality (30) + Learning Feedback (10).
public struct AwarenessScoringService: Sendable {
    public init() {}

    public func score(
        detectionScore: Int,
        evidenceScore: Int,
        selectedResponse: DetectResponseType,
        recommendedResponses: [DetectResponseType],
        priorCompletedCount: Int
    ) -> AwarenessScore {
        let decisionScore: Int
        if recommendedResponses.contains(selectedResponse) {
            decisionScore = 30
        } else if selectedResponse.isSafeAction {
            decisionScore = 20
        } else {
            decisionScore = 0
        }

        let learningScore: Int
        if selectedResponse.isSafeAction {
            learningScore = priorCompletedCount > 0 ? 10 : 8
        } else {
            learningScore = 4
        }

        return AwarenessScore(
            detectionAccuracy: detectionScore,
            evidenceSelection: evidenceScore,
            decisionQuality: decisionScore,
            learningFeedback: learningScore
        )
    }

    public func averageScore(from sessions: [InvestigationSession]) -> AwarenessScore? {
        let completedScores = sessions.compactMap(\.score)
        guard !completedScores.isEmpty else { return nil }

        let count = completedScores.count
        return AwarenessScore(
            detectionAccuracy: completedScores.reduce(0) { $0 + $1.detectionAccuracy } / count,
            evidenceSelection: completedScores.reduce(0) { $0 + $1.evidenceSelection } / count,
            decisionQuality: completedScores.reduce(0) { $0 + $1.decisionQuality } / count,
            learningFeedback: completedScores.reduce(0) { $0 + $1.learningFeedback } / count
        )
    }
}

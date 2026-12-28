import Foundation

/// Evaluates inspected and collected evidence against relevant vs irrelevant clues.
public struct EvidenceEvaluationService: Sendable {
    public struct Evaluation: Equatable, Sendable {
        public let relevantFound: Int
        public let totalRelevant: Int
        public let irrelevantSelected: Int
        public let score: Int
    }

    public init() {}

    public func evaluate(
        collectedIDs: Set<String>,
        inspectedIDs: Set<String>,
        message: SuspiciousMessage,
        maxPoints: Int = 25
    ) -> Evaluation {
        let relevantItems = message.evidence.filter { $0.relevance == .relevant }
        let relevantIDs = Set(relevantItems.map(\.id))
        let irrelevantIDs = Set(message.evidence.filter { $0.relevance == .irrelevant }.map(\.id))

        let effectiveSelected = collectedIDs.union(inspectedIDs.intersection(relevantIDs))
        let relevantFound = effectiveSelected.intersection(relevantIDs).count
        let irrelevantSelected = collectedIDs.intersection(irrelevantIDs).count

        guard !relevantIDs.isEmpty else {
            let inspectedCount = inspectedIDs.count
            let ratio = message.evidence.isEmpty ? 1.0 : Double(inspectedCount) / Double(message.evidence.count)
            return Evaluation(
                relevantFound: inspectedCount,
                totalRelevant: message.evidence.count,
                irrelevantSelected: 0,
                score: min(maxPoints, Int((ratio * Double(maxPoints)).rounded()))
            )
        }

        let recallRatio = Double(relevantFound) / Double(relevantIDs.count)
        let penalty = irrelevantSelected * 3
        let rawScore = Int((recallRatio * Double(maxPoints)).rounded()) - penalty
        return Evaluation(
            relevantFound: relevantFound,
            totalRelevant: relevantIDs.count,
            irrelevantSelected: irrelevantSelected,
            score: min(maxPoints, max(0, rawScore))
        )
    }
}

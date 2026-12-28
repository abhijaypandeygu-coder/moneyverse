import Foundation

/// Evaluates user-selected `ScamCategory` classifications against expected patterns.
public struct ScamIdentificationService: Sendable {
    public struct Evaluation: Equatable, Sendable {
        public let isExactMatch: Bool
        public let matchedCount: Int
        public let expectedCount: Int
        public let score: Int
    }

    public init() {}

    public func evaluate(
        selected: Set<ScamCategory>,
        expected: [ScamCategory],
        maxPoints: Int = 35
    ) -> Evaluation {
        let expectedSet = Set(expected)
        guard !expectedSet.isEmpty else {
            return Evaluation(isExactMatch: false, matchedCount: 0, expectedCount: 0, score: 0)
        }

        let matched = selected.intersection(expectedSet)
        let falsePositives = selected.subtracting(expectedSet)
        let isExact = selected == expectedSet

        if isExact {
            return Evaluation(
                isExactMatch: true,
                matchedCount: matched.count,
                expectedCount: expectedSet.count,
                score: maxPoints
            )
        }

        let recall = Double(matched.count) / Double(expectedSet.count)
        let penalty = falsePositives.count * 8
        let partial = max(0, Int((recall * Double(maxPoints)).rounded()) - penalty)
        return Evaluation(
            isExactMatch: false,
            matchedCount: matched.count,
            expectedCount: expectedSet.count,
            score: min(maxPoints, partial)
        )
    }
}

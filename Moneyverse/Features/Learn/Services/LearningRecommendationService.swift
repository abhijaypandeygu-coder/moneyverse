import Foundation

/// Deterministic rule-based lesson recommendation and personalized reflection services
/// grounded strictly in recorded Module 4 `DecisionHistoryEntry` data.
public struct LearningRecommendationService: Sendable {
    public init() {}

    public func recommendLessons(
        from entries: [DecisionHistoryEntry],
        lessonRecords: [String: LessonProgressRecord],
        dismissedIDs: Set<String>
    ) -> [LearningRecommendation] {
        var recommendations: [LearningRecommendation] = []

        func addIfEligible(
            id: String,
            lessonID: String,
            reason: String,
            supportingIDs: [String],
            priority: Int
        ) {
            guard !dismissedIDs.contains(id) else { return }
            let status = lessonRecords[lessonID]?.status ?? .notStarted
            guard status != .completed && status != .revisited else { return }
            guard let lesson = LessonLibrary.lesson(withID: lessonID) else { return }
            recommendations.append(
                LearningRecommendation(
                    id: id,
                    lessonID: lesson.id,
                    title: lesson.title,
                    reason: reason,
                    supportingDecisionIDs: supportingIDs,
                    priority: priority
                )
            )
        }

        let riskySurvive = entries.filter { $0.world == .survive && $0.netWorthChange.isNegative }
        if !riskySurvive.isEmpty {
            addIfEligible(
                id: "rec.survive.needs_vs_wants",
                lessonID: "lesson.needs_vs_wants",
                reason: "Linked to your recent spending choices in SURVIVE.",
                supportingIDs: riskySurvive.map(\.decisionID),
                priority: 1
            )
        }

        let detectLosses = entries.filter { $0.world == .detect && $0.netWorthChange.isNegative }
        if !detectLosses.isEmpty {
            addIfEligible(
                id: "rec.detect.upi_safety",
                lessonID: "lesson.upi_safety",
                reason: "Reinforces payment-request safety after a simulated DETECT risk.",
                supportingIDs: detectLosses.map(\.decisionID),
                priority: 1
            )
        }

        // General foundational recommendations for uncompleted lessons
        addIfEligible(
            id: "rec.foundation.emergency",
            lessonID: "lesson.emergency_fund",
            reason: "Core foundation for handling unexpected expenses without debt.",
            supportingIDs: [],
            priority: 2
        )
        addIfEligible(
            id: "rec.foundation.compounding",
            lessonID: "lesson.compound_interest",
            reason: "Essential concept behind GROW's long-term projections.",
            supportingIDs: [],
            priority: 2
        )
        addIfEligible(
            id: "rec.foundation.inflation",
            lessonID: "lesson.inflation_purchasing_power",
            reason: "Explains why nominal growth differs from real purchasing power.",
            supportingIDs: [],
            priority: 3
        )

        return recommendations.sorted { $0.priority < $1.priority }
    }
}

public struct PersonalizedReflectionService: Sendable {
    public init() {}

    public func buildSummary(from entries: [DecisionHistoryEntry]) -> PersonalizedReflectionSummary {
        guard entries.count >= 2 else {
            return PersonalizedReflectionSummary(
                totalDecisionsAnalysed: entries.count,
                hasSufficientData: false,
                strongestArea: nil,
                mostFrequentWorld: entries.first?.world,
                patterns: [],
                primaryLearningOpportunity: "Complete more scenarios to discover your decision patterns.",
                recommendedLessonID: "lesson.opportunity_cost",
                practicalTakeaway: "Every recorded choice across SURVIVE, DETECT, and GROW builds your personalized reflection."
            )
        }

        var patterns: [DecisionPattern] = []
        let surviveExpenses = entries.filter { $0.world == .survive && $0.netWorthChange.isNegative }
        if surviveExpenses.count >= 2 {
            patterns.append(DecisionPattern(
                id: "pattern.survive_spending",
                title: "Active Spending Decisions in SURVIVE",
                explanation: "Observed \(surviveExpenses.count) spending choices reducing available cash.",
                observedCount: surviveExpenses.count,
                isPositive: false,
                supportingDecisionIDs: surviveExpenses.map(\.decisionID)
            ))
        }

        let safeDetect = entries.filter { $0.world == .detect && $0.netWorthChange.minorUnits >= 0 }
        if !safeDetect.isEmpty {
            patterns.append(DecisionPattern(
                id: "pattern.safe_detect",
                title: "Evidence-Based Fraud Protection",
                explanation: "Protected funds in \(safeDetect.count) DETECT investigation(s).",
                observedCount: safeDetect.count,
                isPositive: true,
                supportingDecisionIDs: safeDetect.map(\.decisionID)
            ))
        }

        let worldCounts = Dictionary(grouping: entries, by: \.world).mapValues(\.count)
        let topWorld = worldCounts.max(by: { $0.value < $1.value })?.key

        let strongest = safeDetect.isEmpty
            ? "Engaging with financial simulations"
            : "Fraud awareness & safe responses"

        let opportunity = surviveExpenses.count >= 2
            ? "Review budgeting and opportunity cost to preserve emergency reserves."
            : "Explore GROW's compounding and inflation labs to strengthen long-term planning."

        let recommendedLesson = surviveExpenses.count >= 2
            ? "lesson.needs_vs_wants"
            : "lesson.compound_interest"

        return PersonalizedReflectionSummary(
            totalDecisionsAnalysed: entries.count,
            hasSufficientData: true,
            strongestArea: strongest,
            mostFrequentWorld: topWorld,
            patterns: patterns,
            primaryLearningOpportunity: opportunity,
            recommendedLessonID: recommendedLesson,
            practicalTakeaway: "Continue reflecting on trade-offs across immediate needs, safety, and long-term growth."
        )
    }
}

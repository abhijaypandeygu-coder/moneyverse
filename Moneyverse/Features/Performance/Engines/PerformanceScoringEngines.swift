import Foundation

/// Wraps Module 4's authoritative `StabilityEngine` into Module 10's `EvaluatedScore`.
public struct StabilityEvaluationAdapter: Sendable {
    public init() {}

    public func evaluate(stability: FinancialStability) -> EvaluatedScore {
        let indicators: [PerformanceIndicator] = (stability.positiveFactors + stability.negativeFactors).map { factor in
            PerformanceIndicator(
                id: factor.id,
                title: factor.title,
                weightPercent: 0,
                score: factor.impact == .positive ? 85 : 35,
                explanation: factor.detail
            )
        }

        return EvaluatedScore(
            title: "Stability Score",
            score: stability.score,
            previousScore: stability.previousScore,
            classification: stability.category.rawValue,
            indicators: indicators,
            strongestFactor: stability.positiveFactors.first?.title,
            weakestFactor: stability.negativeFactors.first?.title,
            summaryExplanation: stability.category.summaryDescription,
            unavailableReason: nil
        )
    }
}

/// Evaluates scam-awareness performance from recorded Module 6 DETECT investigations.
/// Weights: 40% Scam Identification + 30% Risk Recognition + 30% Safe Response Quality.
public struct AwarenessEvaluationEngine: Sendable {
    public init() {}

    public func evaluate(sessions: [InvestigationSession]) -> EvaluatedScore {
        let completed = sessions.filter { $0.status == .completed && $0.score != nil }
        guard !completed.isEmpty else {
            return EvaluatedScore(
                title: "Awareness Score",
                score: nil,
                previousScore: nil,
                classification: "Unavailable",
                indicators: [],
                strongestFactor: nil,
                weakestFactor: nil,
                summaryExplanation: "Complete at least one DETECT investigation to evaluate your scam awareness.",
                unavailableReason: "No completed DETECT investigations recorded yet."
            )
        }

        let scores = completed.compactMap(\.score)
        let count = Double(scores.count)

        let idAccuracy = Int((scores.reduce(0.0) { $0 + Double($1.detectionAccuracy) / 35.0 } / count * 100.0).rounded())
        let riskRecognition = Int((scores.reduce(0.0) { $0 + Double($1.evidenceSelection) / 25.0 } / count * 100.0).rounded())
        let safeResponse = Int((scores.reduce(0.0) { $0 + Double($1.decisionQuality) / 30.0 } / count * 100.0).rounded())

        let weighted = min(100, max(0, Int((Double(idAccuracy) * 0.40 + Double(riskRecognition) * 0.30 + Double(safeResponse) * 0.30).rounded())))
        let tier = AwarenessTier.tier(for: weighted)

        let indicators = [
            PerformanceIndicator(
                id: "awareness.identification",
                title: "Scam Identification Accuracy",
                weightPercent: 40,
                score: idAccuracy,
                explanation: "Based on \(completed.count) completed DETECT classification(s)."
            ),
            PerformanceIndicator(
                id: "awareness.risk_recognition",
                title: "Risk Recognition",
                weightPercent: 30,
                score: riskRecognition,
                explanation: "Measures relevant warning signs inspected and collected."
            ),
            PerformanceIndicator(
                id: "awareness.safe_response",
                title: "Safe Response Quality",
                weightPercent: 30,
                score: safeResponse,
                explanation: "Evaluates whether safe verification or blocking actions were chosen."
            )
        ]

        let sorted = indicators.sorted { ($0.score ?? 0) > ($1.score ?? 0) }
        return EvaluatedScore(
            title: "Awareness Score",
            score: weighted,
            previousScore: nil,
            classification: tier.rawValue,
            indicators: indicators,
            strongestFactor: sorted.first?.title,
            weakestFactor: sorted.last?.title,
            summaryExplanation: "In-app educational awareness score derived from \(completed.count) completed investigation(s).",
            unavailableReason: nil
        )
    }
}

/// Evaluates financial planning quality from Modules 3, 4, 5, 7, and 8 evidence.
/// Weights: 40% Budgeting Quality + 30% Goal Planning + 30% Decision Consistency.
public struct PlanningEvaluationEngine: Sendable {
    public init() {}

    public func evaluate(
        profile: FinancialProfile,
        surviveSnapshot: SurviveProgressSnapshot?,
        savingsAllocationsCount: Int,
        rippleBranchesCount: Int,
        historyEntries: [DecisionHistoryEntry]
    ) -> EvaluatedScore {
        let hasBudget = surviveSnapshot?.budgetPlan?.isCommitted == true
        let hasPlanningEvidence = hasBudget || savingsAllocationsCount > 0 || rippleBranchesCount > 0 || !historyEntries.isEmpty

        guard hasPlanningEvidence else {
            return EvaluatedScore(
                title: "Planning Score",
                score: nil,
                previousScore: nil,
                classification: "Unavailable",
                indicators: [],
                strongestFactor: nil,
                weakestFactor: nil,
                summaryExplanation: "Complete a budget plan, savings allocation, or decision to evaluate your planning score.",
                unavailableReason: "No budgeting, savings, or planning decisions recorded yet."
            )
        }

        // Budgeting Quality (40%)
        let budgetScore: Int?
        if hasBudget, let plan = surviveSnapshot?.budgetPlan {
            let reservePlanned = plan.amount(for: .emergencyReserve).isPositive
            let withinLimit = plan.totalAllocated <= plan.totalBudget
            budgetScore = withinLimit ? (reservePlanned ? 92 : 70) : 45
        } else if !historyEntries.isEmpty {
            let hasDebt = profile.financialState.debt.isPositive
            budgetScore = hasDebt ? 55 : 75
        } else {
            budgetScore = nil
        }

        // Goal Planning (30%)
        let completedGoals = profile.goals.filter(\.isCompleted).count
        let activeProgressGoals = profile.goals.filter { $0.currentValue > 0 }.count
        let goalScore: Int? = (completedGoals > 0 || activeProgressGoals > 0 || savingsAllocationsCount > 0)
            ? min(100, 50 + completedGoals * 15 + savingsAllocationsCount * 10)
            : nil

        // Decision Consistency (30%)
        let consistencyScore: Int?
        if !historyEntries.isEmpty || rippleBranchesCount > 0 {
            let positiveNetOrZero = historyEntries.filter { $0.netWorthChange.minorUnits >= 0 || $0.stabilityScoreChange >= 0 }.count
            let baseRatio = historyEntries.isEmpty ? 0.7 : Double(positiveNetOrZero) / Double(historyEntries.count)
            consistencyScore = min(100, Int((baseRatio * 80.0).rounded()) + (rippleBranchesCount > 0 ? 15 : 0))
        } else {
            consistencyScore = nil
        }

        var weightedSum = 0.0
        var totalWeight = 0.0
        if let budgetScore { weightedSum += Double(budgetScore) * 0.40; totalWeight += 0.40 }
        if let goalScore { weightedSum += Double(goalScore) * 0.30; totalWeight += 0.30 }
        if let consistencyScore { weightedSum += Double(consistencyScore) * 0.30; totalWeight += 0.30 }

        guard totalWeight > 0 else {
            return EvaluatedScore(
                title: "Planning Score",
                score: nil,
                previousScore: nil,
                classification: "Unavailable",
                indicators: [],
                strongestFactor: nil,
                weakestFactor: nil,
                summaryExplanation: "More planning activity is needed.",
                unavailableReason: "Insufficient planning indicators available."
            )
        }

        let finalScore = min(100, max(0, Int((weightedSum / totalWeight).rounded())))
        let classification: String
        switch finalScore {
        case 80...100: classification = "Strong Planner"
        case 60...79: classification = "Developing Planner"
        case 40...59: classification = "Emerging Planner"
        default: classification = "Needs Focus"
        }

        let indicators = [
            PerformanceIndicator(
                id: "planning.budgeting",
                title: "Budgeting Quality",
                weightPercent: 40,
                score: budgetScore,
                explanation: hasBudget ? "Evaluates your committed SURVIVE budget and emergency reserve." : "Pending SURVIVE budget completion."
            ),
            PerformanceIndicator(
                id: "planning.goals",
                title: "Goal Planning",
                weightPercent: 30,
                score: goalScore,
                explanation: "\(completedGoals) goal(s) completed, \(savingsAllocationsCount) savings allocation(s)."
            ),
            PerformanceIndicator(
                id: "planning.consistency",
                title: "Decision Consistency",
                weightPercent: 30,
                score: consistencyScore,
                explanation: "\(historyEntries.count) recorded decision(s), \(rippleBranchesCount) RIPPLE branch(es)."
            )
        ]

        let availableIndicators = indicators.filter(\.isAvailable).sorted { ($0.score ?? 0) > ($1.score ?? 0) }
        return EvaluatedScore(
            title: "Planning Score",
            score: finalScore,
            previousScore: nil,
            classification: classification,
            indicators: indicators,
            strongestFactor: availableIndicators.first?.title,
            weakestFactor: availableIndicators.last?.title,
            summaryExplanation: "Derived from actual budgeting, goal progress, savings transfers, and timeline exploration.",
            unavailableReason: nil
        )
    }
}

/// Computes the combined MONEYVERSE Overall Performance Index:
/// 35% Stability + 30% Awareness + 35% Planning — only when all 3 dimensions are available.
public struct FinalEvaluationEngine: Sendable {
    public init() {}

    public func buildReport(
        stability: EvaluatedScore,
        awareness: EvaluatedScore,
        planning: EvaluatedScore,
        moduleProgress: [ModuleEvaluationProgress],
        achievements: [AchievementState],
        date: Date = Date()
    ) -> FinalEvaluationReport {
        var missing: [String] = []
        if stability.score == nil { missing.append("Stability") }
        if awareness.score == nil { missing.append("Awareness") }
        if planning.score == nil { missing.append("Planning") }

        let overallIndex: Int?
        let isComplete: Bool
        if let s = stability.score, let a = awareness.score, let p = planning.score {
            overallIndex = min(100, max(0, Int((Double(s) * 0.35 + Double(a) * 0.30 + Double(p) * 0.35).rounded())))
            isComplete = true
        } else {
            overallIndex = nil
            isComplete = false
        }

        var strengths: [PerformanceEvidence] = []
        var improvements: [PerformanceEvidence] = []
        var nextSteps: [String] = []

        if let s = stability.score {
            if s >= 75 {
                strengths.append(PerformanceEvidence(id: "str.stability", sourceModule: "Core Engine", title: "Resilient Financial Position", detail: "Stability Score is \(s)/100 (\(stability.classification)).", isPositive: true))
            } else {
                improvements.append(PerformanceEvidence(id: "imp.stability", sourceModule: "SURVIVE / GROW", title: "Strengthen Emergency Buffer", detail: "Stability Score is \(s)/100. Building dedicated savings improves resilience.", isPositive: false))
                nextSteps.append("Allocate additional funds to your emergency reserve in GROW.")
            }
        }

        if let a = awareness.score {
            if a >= 75 {
                strengths.append(PerformanceEvidence(id: "str.awareness", sourceModule: "DETECT", title: "Strong Fraud Awareness", detail: "Awareness Score is \(a)/100 (\(awareness.classification)).", isPositive: true))
            } else {
                improvements.append(PerformanceEvidence(id: "imp.awareness", sourceModule: "DETECT", title: "Refine Scam Indicator Checks", detail: "Awareness Score is \(a)/100. Revisit sender and UPI verification lessons.", isPositive: false))
                nextSteps.append("Review Scam Education inside LEARN to reinforce red-flag detection.")
            }
        } else {
            nextSteps.append("Complete at least one investigation in DETECT to unlock your Awareness Score.")
        }

        if let p = planning.score {
            if p >= 75 {
                strengths.append(PerformanceEvidence(id: "str.planning", sourceModule: "SURVIVE / GROW", title: "Disciplined Financial Planning", detail: "Planning Score is \(p)/100 (\(planning.classification)).", isPositive: true))
            } else {
                improvements.append(PerformanceEvidence(id: "imp.planning", sourceModule: "SURVIVE / RIPPLE", title: "Improve Planning Consistency", detail: "Planning Score is \(p)/100. Review budget allocations and alternative timelines.", isPositive: false))
                nextSteps.append("Explore alternative decision branches inside RIPPLE.")
            }
        } else {
            nextSteps.append("Complete the SURVIVE budget or a GROW savings transfer to unlock your Planning Score.")
        }

        let unlockedCount = achievements.filter { $0.status == .unlocked }.count
        let reflection: String
        if isComplete, let overallIndex {
            reflection = "Your simulation index is \(overallIndex)/100 (an educational MONEYVERSE metric, not a real-world credit or financial rating). Your decisions created the journey—your progress reveals what you learned."
        } else {
            reflection = "Evaluation is currently incomplete because \(missing.joined(separator: ", ")) score(s) await recorded activity. Continue exploring worlds to unlock your full MONEYVERSE report."
        }

        return FinalEvaluationReport(
            overallIndex: overallIndex,
            isComplete: isComplete,
            missingDimensions: missing,
            stability: stability,
            awareness: awareness,
            planning: planning,
            strengths: strengths,
            improvements: improvements,
            recommendedNextSteps: nextSteps,
            moduleProgress: moduleProgress,
            unlockedAchievementsCount: unlockedCount,
            totalAchievementsCount: achievements.count,
            reflectionStatement: reflection,
            generatedAt: date
        )
    }
}

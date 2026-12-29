import Foundation

/// Pure, deterministic builder assembling Module 12's `FinalFinancialReport` from
/// authoritative Module 4 state/history, Module 8 isolated branches, Module 9 lessons,
/// and Module 10 stability evaluations.
///
/// Never mutates financial state, never fabricates missing history, and never
/// double-counts internal cash ↔ savings transfers.
public struct FinalReportBuilderService: Sendable {
    public static let minimumDecisionsForPatternInsights = 2
    public static let turningPointNetWorthThreshold = Money(rupees: 1000)
    public static let turningPointStabilityThreshold = 5

    private let comparisonService: FutureComparisonService
    private let stabilityAdapter: StabilityEvaluationAdapter

    public init(
        comparisonService: FutureComparisonService = FutureComparisonService(),
        stabilityAdapter: StabilityEvaluationAdapter = StabilityEvaluationAdapter()
    ) {
        self.comparisonService = comparisonService
        self.stabilityAdapter = stabilityAdapter
    }

    public func buildReport(
        sessionID: String,
        configuration: SimulationConfiguration,
        currentState: FinancialState,
        stability: FinancialStability,
        historyEntries: [DecisionHistoryEntry],
        alternativeBranches: [TimelineBranch],
        worldsCompletedCount: Int,
        totalWorldsCount: Int = 4,
        generatedAt: Date = Date()
    ) -> FinalFinancialReport {
        let sortedHistory = historyEntries.sorted { $0.timestamp < $1.timestamp }

        let balanceSummary = buildBalanceSummary(
            configuration: configuration,
            currentState: currentState,
            history: sortedHistory
        )

        let decisionSummary = buildDecisionSummary(from: sortedHistory)

        let stabilityEvaluation = stabilityAdapter.evaluate(stability: stability)
        let reportOutcome = buildReportOutcome(
            balanceSummary: balanceSummary,
            stabilityEvaluation: stabilityEvaluation
        )

        let (insights, hasSufficientData) = buildInsights(
            balanceSummary: balanceSummary,
            entries: decisionSummary.entries,
            stability: stability
        )

        let alternatives = buildAlternativeOutcomes(
            currentState: currentState,
            currentStabilityScore: stability.score,
            branches: alternativeBranches,
            history: sortedHistory,
            generatedAt: generatedAt
        )

        let takeaways = buildTakeaways(
            balanceSummary: balanceSummary,
            entries: decisionSummary.entries,
            alternativesCount: alternatives.count
        )

        return FinalFinancialReport(
            reportID: UUID(),
            schemaVersion: FinalFinancialReport.currentSchemaVersion,
            sessionID: sessionID,
            generatedAt: generatedAt,
            isJourneyComplete: worldsCompletedCount >= totalWorldsCount,
            balanceSummary: balanceSummary,
            decisionSummary: decisionSummary,
            reportOutcome: reportOutcome,
            insights: insights,
            hasSufficientInsightData: hasSufficientData,
            alternativeOutcomes: alternatives,
            takeaways: takeaways,
            reflectionPrompts: Self.defaultReflectionPrompts,
            disclaimer: "This report summarizes your fictional MONEYVERSE simulation using integer paise precision. It is an educational tool and does not represent real financial advice, credit scoring, or guaranteed investment returns."
        )
    }

    // MARK: - 12.1 Final Balance

    private func buildBalanceSummary(
        configuration: SimulationConfiguration,
        currentState: FinancialState,
        history: [DecisionHistoryEntry]
    ) -> FinalBalanceSummary {
        let initialCash: Money
        let initialSavings: Money
        let initialDebt: Money

        if let first = history.first {
            initialCash = first.beforeSnapshot.cashBalance
            initialSavings = first.beforeSnapshot.savingsBalance
            initialDebt = first.beforeSnapshot.debtBalance
        } else {
            initialCash = Money(rupees: Int64(configuration.startingCash.rounded()))
            initialSavings = Money(rupees: Int64(configuration.startingSavings.rounded()))
            initialDebt = Money(rupees: Int64(configuration.startingDebt.rounded()))
        }

        var cashInflows = Money.zeroINR
        var cashOutflows = Money.zeroINR
        var savingsContributions = Money.zeroINR
        var savingsWithdrawals = Money.zeroINR
        var debtBorrowed = Money.zeroINR
        var debtRepaid = Money.zeroINR
        var debtInterest = Money.zeroINR
        var internalToSavings = Money.zeroINR
        var internalToCash = Money.zeroINR

        for entry in history {
            for effect in entry.appliedEffects {
                switch effect {
                case .increaseCash(let amount), .recordIncome(let amount):
                    cashInflows = cashInflows + amount
                case .decreaseCash(let amount), .recordExpense(let amount):
                    cashOutflows = cashOutflows + amount
                case .increaseSavings(let amount):
                    savingsContributions = savingsContributions + amount
                case .decreaseSavings(let amount):
                    savingsWithdrawals = savingsWithdrawals + amount
                case .increaseDebt(let amount):
                    debtBorrowed = debtBorrowed + amount
                case .decreaseDebt(let amount):
                    debtRepaid = debtRepaid + amount
                case .repayDebtFromCash(let amount):
                    cashOutflows = cashOutflows + amount
                    debtRepaid = debtRepaid + amount
                case .applyDebtInterest(let amount):
                    debtInterest = debtInterest + amount
                case .transferCashToSavings(let amount):
                    // Tracked strictly as an internal transfer, never new wealth.
                    internalToSavings = internalToSavings + amount
                case .transferSavingsToCash(let amount):
                    internalToCash = internalToCash + amount
                }
            }
        }

        return FinalBalanceSummary(
            initialCash: initialCash,
            finalCash: currentState.availableCash,
            cashInflows: cashInflows,
            cashOutflows: cashOutflows,
            initialSavings: initialSavings,
            finalSavings: currentState.savings,
            savingsContributions: savingsContributions,
            savingsWithdrawals: savingsWithdrawals,
            initialDebt: initialDebt,
            finalDebt: currentState.debt,
            debtBorrowed: debtBorrowed,
            debtRepaid: debtRepaid,
            debtInterestApplied: debtInterest,
            internalTransfersToSavings: internalToSavings,
            internalTransfersToCash: internalToCash,
            hasRecordedHistory: !history.isEmpty
        )
    }

    // MARK: - 12.2 Decision Summary

    private func buildDecisionSummary(from history: [DecisionHistoryEntry]) -> DecisionSummaryReport {
        var worldCounts: [WorldIdentifier: Int] = [:]
        var entries: [ReportDecisionEntry] = []

        for (index, item) in history.enumerated() {
            worldCounts[item.world, default: 0] += 1

            let cashDelta = item.afterSnapshot.cashBalance - item.beforeSnapshot.cashBalance
            let savingsDelta = item.afterSnapshot.savingsBalance - item.beforeSnapshot.savingsBalance
            let debtDelta = item.afterSnapshot.debtBalance - item.beforeSnapshot.debtBalance
            let netWorthDelta = item.afterSnapshot.netWorth - item.beforeSnapshot.netWorth
            let stabDelta = item.afterSnapshot.stabilityScore - item.beforeSnapshot.stabilityScore

            let turningPointReason: String?
            if abs(netWorthDelta.minorUnits) >= Self.turningPointNetWorthThreshold.minorUnits {
                turningPointReason = "Net worth shifted by \(netWorthDelta.formatted(showSign: true))."
            } else if abs(stabDelta) >= Self.turningPointStabilityThreshold {
                turningPointReason = "Stability shifted by \(stabDelta > 0 ? "+\(stabDelta)" : "\(stabDelta)") pts."
            } else if !debtDelta.isZero {
                turningPointReason = "Debt changed by \(debtDelta.formatted(showSign: true))."
            } else {
                turningPointReason = nil
            }

            entries.append(
                ReportDecisionEntry(
                    id: item.executionID,
                    sequenceNumber: index + 1,
                    decisionID: item.decisionID,
                    scenarioID: item.scenarioID,
                    world: item.world,
                    category: item.category,
                    decisionTitle: item.decisionTitle,
                    selectedOptionTitle: item.selectedOptionTitle,
                    outcomeNarrative: item.outcomeNarrative,
                    educationalLesson: item.educationalLesson,
                    cashDelta: cashDelta,
                    savingsDelta: savingsDelta,
                    debtDelta: debtDelta,
                    netWorthDelta: netWorthDelta,
                    stabilityDelta: stabDelta,
                    beforeNetWorth: item.beforeSnapshot.netWorth,
                    afterNetWorth: item.afterSnapshot.netWorth,
                    beforeStability: item.beforeSnapshot.stabilityScore,
                    afterStability: item.afterSnapshot.stabilityScore,
                    timestamp: item.timestamp,
                    isTurningPoint: turningPointReason != nil,
                    turningPointReason: turningPointReason
                )
            )
        }

        let orderedWorldCounts = WorldIdentifier.allCases.compactMap { world -> WorldDecisionCount? in
            let count = worldCounts[world, default: 0]
            return count > 0 ? WorldDecisionCount(world: world, count: count) : nil
        }

        return DecisionSummaryReport(
            totalDecisions: entries.count,
            countsByWorld: orderedWorldCounts,
            turningPoints: entries.filter(\.isTurningPoint),
            entries: entries
        )
    }

    // MARK: - 12.3 Financial Report

    private func buildReportOutcome(
        balanceSummary: FinalBalanceSummary,
        stabilityEvaluation: EvaluatedScore
    ) -> FinancialReportOutcome {
        let delta = balanceSummary.netWorthChange
        let label: String
        let explanation: String

        if !balanceSummary.hasRecordedHistory {
            label = "Baseline State"
            explanation = "No financial decisions have been executed yet. Complete scenarios in SURVIVE, DETECT, or GROW to generate a full outcome comparison."
        } else if delta.isPositive && balanceSummary.finalDebt.isZero {
            label = "Strong Financial Position"
            explanation = "Your net worth increased by \(delta.formatted(showSign: true)) with zero outstanding debt."
        } else if delta.isZero && balanceSummary.finalDebt.isZero {
            label = "Capital Preserved"
            explanation = "Your net worth remained steady at \(balanceSummary.finalNetWorth.formatted()), reflecting disciplined transfers or neutral choices."
        } else if balanceSummary.finalDebt.isPositive {
            label = "Debt Exposure Present"
            explanation = "Outstanding debt of \(balanceSummary.finalDebt.formatted()) is tracked as a liability reducing your net worth to \(balanceSummary.finalNetWorth.formatted())."
        } else {
            label = "Net Worth Decreased"
            explanation = "Your net worth changed by \(delta.formatted(showSign: true)) after recorded expenses or unexpected events."
        }

        let composition: [BalanceCompositionItem] = [
            BalanceCompositionItem(id: "cash", label: "Available Cash", amount: balanceSummary.finalCash, isLiability: false),
            BalanceCompositionItem(id: "savings", label: "Savings", amount: balanceSummary.finalSavings, isLiability: false),
            BalanceCompositionItem(id: "debt", label: "Debt (Liability)", amount: balanceSummary.finalDebt, isLiability: true)
        ]

        let internalTransfers = balanceSummary.internalTransfersToSavings + balanceSummary.internalTransfersToCash
        let netExternalCashFlow = balanceSummary.cashInflows - balanceSummary.cashOutflows

        return FinancialReportOutcome(
            outcomeLabel: label,
            outcomeExplanation: explanation,
            stabilityScore: stabilityEvaluation.score ?? 0,
            stabilityClassification: stabilityEvaluation.classification,
            compositionItems: composition,
            externalInflows: balanceSummary.cashInflows,
            externalOutflows: balanceSummary.cashOutflows,
            internalTransfers: internalTransfers,
            netExternalCashFlow: netExternalCashFlow
        )
    }

    // MARK: - 12.4 Strengths & Weaknesses

    private func buildInsights(
        balanceSummary: FinalBalanceSummary,
        entries: [ReportDecisionEntry],
        stability: FinancialStability
    ) -> ([DecisionInsight], Bool) {
        guard entries.count >= Self.minimumDecisionsForPatternInsights else {
            return ([], false)
        }

        var insights: [DecisionInsight] = []

        // Savings / Reserve habit
        if balanceSummary.finalSavings.isPositive {
            let ids = entries.filter { $0.savingsDelta.isPositive }.map(\.decisionID)
            insights.append(
                DecisionInsight(
                    id: "insight.strength.savings",
                    kind: .strength,
                    title: "Built Dedicated Savings",
                    evidenceDetail: "Final savings reached \(balanceSummary.finalSavings.formatted()) (including \(balanceSummary.internalTransfersToSavings.formatted()) moved internally from cash).",
                    decisionQualityNote: "Separating reserves from spending cash reflects intentional planning.",
                    outcomeQualityNote: "Even though internal transfers don't change net worth immediately, they protect resilience.",
                    evidenceDecisionIDs: ids,
                    relatedLessonID: "lesson.emergency_fund"
                )
            )
        } else {
            insights.append(
                DecisionInsight(
                    id: "insight.weakness.no_savings",
                    kind: .weakness,
                    title: "No Emergency Reserve Set Aside",
                    evidenceDetail: "Final savings balance is ₹0 despite \(entries.count) recorded decision(s).",
                    decisionQualityNote: "Keeping all funds in liquid cash leaves reserves undifferentiated from spending money.",
                    outcomeQualityNote: "An unexpected expense can directly reduce cash or trigger borrowing.",
                    evidenceDecisionIDs: [],
                    relatedLessonID: "lesson.emergency_fund"
                )
            )
        }

        // Debt discipline
        if balanceSummary.finalDebt.isZero {
            insights.append(
                DecisionInsight(
                    id: "insight.strength.debt_free",
                    kind: .strength,
                    title: "Remained Debt-Free",
                    evidenceDetail: "Finished with ₹0 outstanding liabilities across \(entries.count) decision(s).",
                    decisionQualityNote: "Funding needs without borrowing avoids compounding interest obligations.",
                    outcomeQualityNote: "Full asset value translates directly into net worth.",
                    evidenceDecisionIDs: [],
                    relatedLessonID: "lesson.delayed_consequences"
                )
            )
        } else {
            let debtEntries = entries.filter { $0.debtDelta.isPositive }.map(\.decisionID)
            insights.append(
                DecisionInsight(
                    id: "insight.weakness.debt_added",
                    kind: .weakness,
                    title: "Outstanding Debt Liability",
                    evidenceDetail: "Debt ended at \(balanceSummary.finalDebt.formatted()).",
                    decisionQualityNote: "Borrowing can solve an urgent shortfall, but carries repayment pressure.",
                    outcomeQualityNote: "A necessary emergency loan can be a reasonable short-term choice with a poor immediate net-worth outcome.",
                    evidenceDecisionIDs: debtEntries,
                    relatedLessonID: "lesson.delayed_consequences"
                )
            )
        }

        // Largest positive stability/net-worth choice
        if let best = entries.max(by: { $0.stabilityDelta < $1.stabilityDelta }), best.stabilityDelta > 0 {
            insights.append(
                DecisionInsight(
                    id: "insight.strength.stability_boost",
                    kind: .strength,
                    title: "Resilience-Boosting Choice",
                    evidenceDetail: "“\(best.selectedOptionTitle)” in \(best.world.title) improved stability by +\(best.stabilityDelta) pts.",
                    decisionQualityNote: "Decision aligned with preserving buffer and reducing risk.",
                    outcomeQualityNote: "Stability moved from \(best.beforeStability) to \(best.afterStability).",
                    evidenceDecisionIDs: [best.decisionID],
                    relatedLessonID: best.world == .detect ? "lesson.phishing_indicators" : "lesson.budget_allocation"
                )
            )
        }

        // Largest negative net-worth choice (explicitly distinguishing quality vs outcome)
        if let steepest = entries.min(by: { $0.netWorthDelta < $1.netWorthDelta }), steepest.netWorthDelta.isNegative {
            insights.append(
                DecisionInsight(
                    id: "insight.weakness.steepest_drop",
                    kind: .weakness,
                    title: "Largest Financial Drawdown",
                    evidenceDetail: "“\(steepest.selectedOptionTitle)” in \(steepest.world.title) reduced net worth by \(steepest.netWorthDelta.formatted(showSign: true)).",
                    decisionQualityNote: "Review whether this outflow was an unavoidable essential or a preventable risk.",
                    outcomeQualityNote: "A negative balance change does not always indicate a bad decision if it covered a genuine need.",
                    evidenceDecisionIDs: [steepest.decisionID],
                    relatedLessonID: "lesson.opportunity_cost"
                )
            )
        }

        // Include Module 10 stability caution if vulnerable/critical
        if stability.score < 60 {
            insights.append(
                DecisionInsight(
                    id: "insight.weakness.low_stability",
                    kind: .weakness,
                    title: "Low Financial Stability (\(stability.score)/100)",
                    evidenceDetail: "Current classification is \(stability.category.rawValue).",
                    decisionQualityNote: "Prioritize essential needs and avoid unverified or discretionary drains.",
                    outcomeQualityNote: "Rebuilding buffer improves future flexibility against surprises.",
                    evidenceDecisionIDs: [],
                    relatedLessonID: "lesson.needs_vs_wants"
                )
            )
        }

        return (insights, true)
    }

    // MARK: - 12.5 Alternative Outcome (Module 8 Integration)

    private func buildAlternativeOutcomes(
        currentState: FinancialState,
        currentStabilityScore: Int,
        branches: [TimelineBranch],
        history: [DecisionHistoryEntry],
        generatedAt: Date
    ) -> [AlternativeOutcomeSummary] {
        guard !branches.isEmpty else { return [] }

        let actualSnapshot = FinancialStateSnapshot(
            state: currentState,
            stabilityScore: currentStabilityScore,
            timestamp: generatedAt
        )

        return branches.map { branch in
            let matchingEntry = history.first { $0.decisionID == branch.branchingDecisionID }
            let causeTitle = matchingEntry?.decisionTitle ?? branch.name
            let comparison = comparisonService.compare(
                primaryLabel: "Actual Path",
                primarySnapshot: actualSnapshot,
                alternativeLabel: branch.name,
                alternativeSnapshot: branch.resultingSnapshot,
                causeDecisionTitle: causeTitle
            )

            let explanation: String
            if comparison.netWorthDifference.isPositive {
                explanation = "Hypothetical branch “\(branch.name)” projects \(comparison.netWorthDifference.formatted(showSign: true)) higher net worth than your current actual balance."
            } else if comparison.netWorthDifference.isNegative {
                let absDiff = Money(minorUnits: abs(comparison.netWorthDifference.minorUnits))
                explanation = "Your actual path outperformed the hypothetical branch “\(branch.name)” by \(absDiff.formatted())."
            } else {
                explanation = "Net worth matches between paths, though cash, savings, or stability allocation differs."
            }

            return AlternativeOutcomeSummary(
                id: branch.branchID,
                branchName: branch.name,
                causeDecisionTitle: causeTitle,
                isHypothetical: true,
                comparison: comparison,
                explanation: explanation
            )
        }
    }

    // MARK: - 12.6 Final Takeaways

    private func buildTakeaways(
        balanceSummary: FinalBalanceSummary,
        entries: [ReportDecisionEntry],
        alternativesCount: Int
    ) -> [FinalTakeaway] {
        var takeaways: [FinalTakeaway] = []

        if balanceSummary.finalSavings.isPositive {
            takeaways.append(
                FinalTakeaway(
                    id: "takeaway.emergency_buffer",
                    title: "Reserves Create Options",
                    world: .survive,
                    summary: "You ended with \(balanceSummary.finalSavings.formatted()) in savings—a practical shield against unexpected costs.",
                    evidenceDetail: "Internal transfers of \(balanceSummary.internalTransfersToSavings.formatted()) preserved assets without changing net worth.",
                    actionTip: "Keep emergency funds separate from everyday spending cash.",
                    lessonID: "lesson.emergency_fund"
                )
            )
        } else {
            takeaways.append(
                FinalTakeaway(
                    id: "takeaway.build_reserve",
                    title: "Build a Reserve Early",
                    world: .survive,
                    summary: "Setting aside even a modest emergency reserve prevents minor surprises from turning into debt.",
                    evidenceDetail: "Final savings balance: ₹0.",
                    actionTip: "Try allocating a small reserve first in SURVIVE or transferring funds in GROW.",
                    lessonID: "lesson.emergency_fund"
                )
            )
        }

        let detectCount = entries.filter { $0.world == .detect }.count
        if detectCount > 0 {
            takeaways.append(
                FinalTakeaway(
                    id: "takeaway.verify_first",
                    title: "Pause & Verify Before Acting",
                    world: .detect,
                    summary: "You navigated \(detectCount) DETECT decision(s). Scammers rely on urgency and impersonation to bypass careful checks.",
                    evidenceDetail: "Recorded across DETECT investigations.",
                    actionTip: "Never share an OTP or enter a UPI PIN to receive money.",
                    lessonID: "lesson.upi_safety"
                )
            )
        } else {
            takeaways.append(
                FinalTakeaway(
                    id: "takeaway.explore_detect",
                    title: "Protect What You Build",
                    world: .detect,
                    summary: "Financial growth can be wiped out in seconds by phishing or fake payment requests.",
                    evidenceDetail: "No DETECT decisions recorded yet.",
                    actionTip: "Open DETECT to practice spotting suspicious senders, links, and collect requests.",
                    lessonID: "lesson.phishing_indicators"
                )
            )
        }

        if alternativesCount > 0 {
            takeaways.append(
                FinalTakeaway(
                    id: "takeaway.ripple_explored",
                    title: "Compare Paths Before Committing",
                    world: .ripple,
                    summary: "You explored \(alternativesCount) isolated alternative branch(es) without altering your original history.",
                    evidenceDetail: "Alternative outcomes remain clearly labeled as hypothetical.",
                    actionTip: "Use RIPPLE to inspect delayed consequences whenever facing a major trade-off.",
                    lessonID: "lesson.opportunity_cost"
                )
            )
        } else {
            takeaways.append(
                FinalTakeaway(
                    id: "takeaway.opportunity_cost",
                    title: "Every Choice Has a Cost",
                    world: .ripple,
                    summary: "Spending money today also spends the flexibility or future compounding those rupees could have generated.",
                    evidenceDetail: "No alternative RIPPLE branches created yet.",
                    actionTip: "Visit RIPPLE to test what could have happened under a different choice.",
                    lessonID: "lesson.opportunity_cost"
                )
            )
        }

        return takeaways
    }

    public static let defaultReflectionPrompts: [ReflectionPrompt] = [
        ReflectionPrompt(
            id: "prompt.most_impactful",
            question: "Which single decision changed your financial path the most?",
            guidance: "Consider both immediate balance changes and how it affected your stability."
        ),
        ReflectionPrompt(
            id: "prompt.do_differently",
            question: "If you could replay this simulation, what would you do differently?",
            guidance: "Think about spending trade-offs, reserves, or scam verification habits."
        ),
        ReflectionPrompt(
            id: "prompt.real_world_lesson",
            question: "What is one habit from MONEYVERSE you want to carry into real life?",
            guidance: "Short, specific commitments are easiest to remember."
        )
    ]
}

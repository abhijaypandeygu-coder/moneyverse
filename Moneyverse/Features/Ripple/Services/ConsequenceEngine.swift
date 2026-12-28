import Foundation

/// Deterministic engine evaluating immediate, delayed, and cross-world consequences.
public struct ConsequenceEngine: Sendable {
    private let rules: [ConsequenceRule]

    public init(rules: [ConsequenceRule] = ConsequenceRuleLibrary.rules) {
        self.rules = rules
    }

    public func evaluateConsequences(for event: TimelineEvent) -> [RippleConsequence] {
        var results: [RippleConsequence] = []

        let cashDiff = event.afterSnapshot.cashBalance - event.beforeSnapshot.cashBalance
        let savingsDiff = event.afterSnapshot.savingsBalance - event.beforeSnapshot.savingsBalance
        let debtDiff = event.afterSnapshot.debtBalance - event.beforeSnapshot.debtBalance
        let stabDiff = event.afterSnapshot.stabilityScore - event.beforeSnapshot.stabilityScore

        results.append(
            RippleConsequence(
                id: "cons.imm.\(event.eventID)",
                sourceDecisionID: event.decisionID,
                timing: .immediate,
                kind: .directFinancial,
                relatedWorld: event.world,
                effectiveStepOffset: 0,
                title: "Immediate Balance Impact",
                explanation: "Cash \(cashDiff.formatted(showSign: true)), Savings \(savingsDiff.formatted(showSign: true)), Debt \(debtDiff.formatted(showSign: true)), Stability \(stabDiff >= 0 ? "+\(stabDiff)" : "\(stabDiff)").",
                cashImpact: cashDiff,
                savingsImpact: savingsDiff,
                debtImpact: debtDiff,
                stabilityImpact: stabDiff
            )
        )

        for rule in rules where rule.matches(event) {
            results.append(
                RippleConsequence(
                    id: "cons.\(rule.id).\(event.eventID)",
                    sourceDecisionID: event.decisionID,
                    timing: rule.timing,
                    kind: .derivedFinancial,
                    relatedWorld: rule.sourceWorld,
                    targetWorld: rule.targetWorld,
                    effectiveStepOffset: rule.stepOffset,
                    title: rule.title,
                    explanation: rule.explanationTemplate,
                    cashImpact: .zeroINR,
                    savingsImpact: .zeroINR,
                    debtImpact: .zeroINR,
                    stabilityImpact: 0
                )
            )
        }

        return results
    }
}

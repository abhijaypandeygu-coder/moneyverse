import Foundation

/// Explicit deterministic cross-world consequence rules connecting SURVIVE, DETECT, and GROW.
public enum ConsequenceRuleLibrary {
    public static let rules: [ConsequenceRule] = [
        // SURVIVE -> GROW
        ConsequenceRule(
            id: "rule.survive_to_grow.cash_preservation",
            sourceWorld: .survive,
            targetWorld: .grow,
            timing: .crossWorld,
            title: "Liquidity Preserved for Growth",
            explanationTemplate: "Keeping expenses controlled in SURVIVE leaves more available cash for future savings contributions in GROW.",
            stepOffset: 1,
            matches: { event in
                event.world == .survive && event.netWorthChange.minorUnits >= 0
            }
        ),
        ConsequenceRule(
            id: "rule.survive_to_grow.spending_tradeoff",
            sourceWorld: .survive,
            targetWorld: .grow,
            timing: .delayed,
            title: "Reduced Savings Capacity",
            explanationTemplate: "Spending in SURVIVE reduces immediate liquidity, lowering the amount available to transfer into GROW savings.",
            stepOffset: 1,
            matches: { event in
                event.world == .survive && event.netWorthChange.isNegative
            }
        ),
        // DETECT -> GROW
        ConsequenceRule(
            id: "rule.detect_to_grow.loss_avoided",
            sourceWorld: .detect,
            targetWorld: .grow,
            timing: .crossWorld,
            title: "Protected Funds Preserved",
            explanationTemplate: "Avoiding a suspicious request in DETECT preserves capital that remains available for emergency reserves or GROW.",
            stepOffset: 1,
            matches: { event in
                event.world == .detect && event.netWorthChange.minorUnits >= 0
            }
        ),
        ConsequenceRule(
            id: "rule.detect_to_survive.scam_loss",
            sourceWorld: .detect,
            targetWorld: .survive,
            timing: .crossWorld,
            title: "Fraud Loss Tightens Cash Buffer",
            explanationTemplate: "A simulated fraud loss reduces available cash, increasing vulnerability to unexpected expenses in SURVIVE.",
            stepOffset: 1,
            matches: { event in
                event.world == .detect && event.netWorthChange.isNegative
            }
        ),
        // GROW -> SURVIVE
        ConsequenceRule(
            id: "rule.grow_to_survive.buffer_boost",
            sourceWorld: .grow,
            targetWorld: .survive,
            timing: .crossWorld,
            title: "Stronger Emergency Resilience",
            explanationTemplate: "Allocating money into savings in GROW strengthens your reserve against future SURVIVE shocks.",
            stepOffset: 1,
            matches: { event in
                event.world == .grow && event.afterSnapshot.savingsBalance > event.beforeSnapshot.savingsBalance
            }
        )
    ]

    /// Guided first-time example for users exploring RIPPLE before completing prior worlds.
    public struct GuidedExample: Sendable {
        public let decisionTitle: String
        public let originalActionTitle: String
        public let originalEffects: [DecisionEffect]
        public let alternativeActionTitle: String
        public let alternativeEffects: [DecisionEffect]
        public let baseState: FinancialState
    }

    public static func makeGuidedExample(configuration: SimulationConfiguration = .default) -> GuidedExample {
        GuidedExample(
            decisionTitle: "Discretionary ₹1,500 Purchase",
            originalActionTitle: "Spend ₹1,500 Immediately",
            originalEffects: [.recordExpense(Money(rupees: 1_500))],
            alternativeActionTitle: "Preserve ₹1,500 in Savings",
            alternativeEffects: [.transferCashToSavings(Money(rupees: 1_500))],
            baseState: FinancialState.initial(from: configuration)
        )
    }
}

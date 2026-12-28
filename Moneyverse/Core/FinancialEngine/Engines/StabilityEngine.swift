import Foundation

/// Authoritative 0-100 Financial Stability Engine shared by Module 3 and Module 4.
///
/// Weights (total 100 points):
/// - Liquidity / Available Cash Buffer: 35 pts
/// - Savings Resilience: 25 pts
/// - Debt Burden: 25 pts
/// - Decision & Cashflow Behaviour: 15 pts
public struct StabilityEngine: Sendable {
    public let thresholds: StabilityThresholds

    public init(thresholds: StabilityThresholds = .default) {
        self.thresholds = thresholds
    }

    public func evaluate(
        state: FinancialState,
        scenarioProgress: ScenarioProgress = ScenarioProgress(),
        history: [Int] = [],
        configuration: SimulationConfiguration = .default
    ) -> FinancialStability {
        var positiveFactors: [StabilityFactor] = []
        var negativeFactors: [StabilityFactor] = []
        var recommendations: [String] = []

        // 1. Liquidity / Available Cash Buffer (0..35)
        let cashBaseline = max(1.0, Double(configuration.initialAvailableCash.minorUnits))
        let cashRatio = Double(max(0, state.availableCash.minorUnits)) / cashBaseline
        let liquidityPoints: Int
        if cashRatio >= 2.0 {
            liquidityPoints = 35
            positiveFactors.append(StabilityFactor(
                id: "liquidity.strong",
                title: "Strong Cash Cushion",
                impact: .positive,
                detail: "Available cash (\(state.availableCash.formatted())) provides broad short-term flexibility."
            ))
        } else if cashRatio >= 1.0 {
            liquidityPoints = 25
            positiveFactors.append(StabilityFactor(
                id: "liquidity.baseline",
                title: "Baseline Cash Available",
                impact: .positive,
                detail: "Available cash (\(state.availableCash.formatted())) covers your starting monthly buffer."
            ))
        } else if cashRatio > 0.25 {
            liquidityPoints = Int((cashRatio * 25.0).rounded())
            negativeFactors.append(StabilityFactor(
                id: "liquidity.thin",
                title: "Thin Cash Buffer",
                impact: .negative,
                detail: "Available cash (\(state.availableCash.formatted())) is below your initial baseline."
            ))
            recommendations.append("Keep essential spending disciplined to rebuild your available cash buffer.")
        } else {
            liquidityPoints = max(0, Int((cashRatio * 20.0).rounded()))
            negativeFactors.append(StabilityFactor(
                id: "liquidity.critical",
                title: "Critically Low Liquidity",
                impact: .negative,
                detail: "Available cash (\(state.availableCash.formatted())) leaves minimal room for unexpected costs."
            ))
            recommendations.append("Prioritize immediate cash preservation in SURVIVE scenarios.")
        }

        // 2. Savings Resilience (0..25)
        let targetSavings = max(1.0, Double(configuration.emergencyReserveTarget.minorUnits))
        let savingsRatio = Double(max(0, state.savings.minorUnits)) / targetSavings
        let savingsPoints = min(25, Int((min(savingsRatio, 1.25) / 1.25 * 25.0).rounded()))
        if state.savings.minorUnits >= configuration.emergencyReserveTarget.minorUnits {
            positiveFactors.append(StabilityFactor(
                id: "savings.target_met",
                title: "Emergency Reserve Funded",
                impact: .positive,
                detail: "Savings of \(state.savings.formatted()) meet or exceed your \(configuration.emergencyReserveTarget.formatted()) reserve target."
            ))
        } else if state.savings.minorUnits > 0 {
            positiveFactors.append(StabilityFactor(
                id: "savings.growing",
                title: "Active Savings Reserve",
                impact: .positive,
                detail: "You have set aside \(state.savings.formatted()) toward your \(configuration.emergencyReserveTarget.formatted()) target."
            ))
            recommendations.append("Continue growing savings toward \(configuration.emergencyReserveTarget.formatted()) to reach the Stable tier.")
        } else {
            negativeFactors.append(StabilityFactor(
                id: "savings.empty",
                title: "No Emergency Savings Yet",
                impact: .negative,
                detail: "Savings are currently ₹0, leaving unexpected expenses dependent on cash flow."
            ))
            recommendations.append("Transfer a portion of available cash into savings to build emergency resilience.")
        }

        // 3. Debt Burden (0..25)
        let debtPoints: Int
        if state.debt.minorUnits <= 0 {
            debtPoints = 25
            positiveFactors.append(StabilityFactor(
                id: "debt.zero",
                title: "Zero Debt Obligation",
                impact: .positive,
                detail: "You currently carry no liabilities, keeping future cash flow unencumbered."
            ))
        } else {
            let assetDenominator = max(
                Double(configuration.initialAvailableCash.minorUnits),
                Double(max(0, state.totalAssets.minorUnits))
            )
            let debtRatio = Double(state.debt.minorUnits) / assetDenominator
            debtPoints = max(0, 25 - Int((min(debtRatio, 1.25) * 20.0).rounded()))
            negativeFactors.append(StabilityFactor(
                id: "debt.active",
                title: "Outstanding Debt",
                impact: .negative,
                detail: "Liabilities of \(state.debt.formatted()) reduce net worth and future flexibility."
            ))
            recommendations.append("Avoid high-interest borrowing and prioritize reducing \(state.debt.formatted()) in debt.")
        }

        // 4. Decision & Cashflow Behaviour (0..15)
        var behaviourPoints = 10
        if state.expenses.minorUnits > state.income.minorUnits && state.income.minorUnits > 0 {
            behaviourPoints -= 4
            negativeFactors.append(StabilityFactor(
                id: "cashflow.deficit",
                title: "Expenses Exceed Income",
                impact: .negative,
                detail: "Current expenses (\(state.expenses.formatted())) outpace income (\(state.income.formatted()))."
            ))
            recommendations.append("Rebalance recurring expenses so they stay below monthly income.")
        }
        if scenarioProgress.correctlyIdentifiedDecisions > 0 {
            let bonus = min(5, scenarioProgress.correctlyIdentifiedDecisions)
            behaviourPoints += bonus
            positiveFactors.append(StabilityFactor(
                id: "decisions.sound",
                title: "Sound Decision Track Record",
                impact: .positive,
                detail: "\(scenarioProgress.correctlyIdentifiedDecisions) sound financial or scam-detection decisions recorded."
            ))
        }
        behaviourPoints = min(15, max(0, behaviourPoints))

        let totalScore = min(100, max(0, liquidityPoints + savingsPoints + debtPoints + behaviourPoints))
        let category = thresholds.category(for: totalScore)

        let previousScore = history.count >= 2 ? history[history.count - 2] : nil
        let trend: StabilityTrend
        if let previousScore {
            if totalScore > previousScore { trend = .improving }
            else if totalScore < previousScore { trend = .declining }
            else { trend = .stable }
        } else {
            trend = .initial
        }

        return FinancialStability(
            score: totalScore,
            previousScore: previousScore,
            category: category,
            trend: trend,
            history: history,
            positiveFactors: positiveFactors,
            negativeFactors: negativeFactors,
            recommendations: recommendations
        )
    }
}

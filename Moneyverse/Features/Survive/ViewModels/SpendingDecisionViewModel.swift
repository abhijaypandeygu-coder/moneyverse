import Foundation
import Observation

/// ViewModel for Needs-vs-Wants discretionary spending decisions with Opportunity Cost analysis.
@MainActor
@Observable
public final class SpendingDecisionViewModel {
    public let decision: FinancialDecision
    public let opportunityCost: OpportunityCost
    public var selectedOptionID: String?

    public init(
        decision: FinancialDecision,
        currentState: FinancialState,
        configuration: SimulationConfiguration = .default,
        opportunityCostService: OpportunityCostService = OpportunityCostService()
    ) {
        self.decision = decision
        let purchaseAmount = Self.primaryPurchaseAmount(from: decision)
        self.opportunityCost = opportunityCostService.analyze(
            purchaseAmount: purchaseAmount,
            currentState: currentState,
            configuration: configuration
        )
    }

    public var selectedOption: DecisionOption? {
        guard let selectedOptionID else { return nil }
        return decision.option(withID: selectedOptionID)
    }

    private static func primaryPurchaseAmount(from decision: FinancialDecision) -> Money {
        guard let firstOption = decision.options.first else { return .zeroINR }
        for effect in firstOption.effects {
            switch effect {
            case .recordExpense(let amount), .decreaseCash(let amount):
                return amount
            default:
                continue
            }
        }
        return .zeroINR
    }
}

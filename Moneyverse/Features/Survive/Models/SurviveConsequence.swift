import Foundation

public enum BudgetStatus: String, Codable, Equatable, Sendable {
    case withinBudget = "Within Budget"
    case nearlyExhausted = "Budget Nearly Exhausted"
    case overallocated = "Overallocated"
    case emergencyReserveDepleted = "Emergency Reserve Depleted"
    case insufficientFunds = "Insufficient Funds"
}

/// Educational consequence summary derived strictly from Module 4 `DecisionOutcome`.
public struct SurviveConsequence: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let decisionTitle: String
    public let selectedOptionTitle: String
    public let outcome: DecisionOutcome
    public let budgetStatus: BudgetStatus
    public let stabilityFactors: [StabilityFactor]
    public let nextActionTitle: String

    public init(
        id: UUID = UUID(),
        decisionTitle: String,
        selectedOptionTitle: String,
        outcome: DecisionOutcome,
        budgetStatus: BudgetStatus,
        stabilityFactors: [StabilityFactor],
        nextActionTitle: String = "Continue"
    ) {
        self.id = id
        self.decisionTitle = decisionTitle
        self.selectedOptionTitle = selectedOptionTitle
        self.outcome = outcome
        self.budgetStatus = budgetStatus
        self.stabilityFactors = stabilityFactors
        self.nextActionTitle = nextActionTitle
    }
}

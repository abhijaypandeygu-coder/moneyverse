import Foundation

/// Domain categories for financial decisions across all MONEYVERSE worlds.
public enum DecisionCategory: String, Codable, Equatable, CaseIterable, Sendable {
    case spending = "Spending"
    case saving = "Saving"
    case borrowing = "Borrowing"
    case repayment = "Repayment"
    case investmentSimulation = "Investment Simulation"
    case scamResponse = "Scam Response"
    case emergency = "Emergency"
    case income = "Income"
}

/// Risk classification metadata for a decision option.
public enum DecisionRiskLevel: String, Codable, Equatable, Sendable {
    case low = "Low Risk"
    case moderate = "Moderate Risk"
    case high = "High Risk"
}

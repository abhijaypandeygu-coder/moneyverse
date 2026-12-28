import Foundation

/// Ordered steps in the continuous SURVIVE financial survival journey.
public enum SurviveStep: Int, Codable, Equatable, CaseIterable, Sendable {
    case introduction = 0
    case budgetAllocation = 1
    case essentialExpenses = 2
    case discretionarySpending = 3
    case emergencyEvent = 4
    case completion = 5

    public var title: String {
        switch self {
        case .introduction: return "The First ₹10,000"
        case .budgetAllocation: return "Budget Allocation"
        case .essentialExpenses: return "Essential Expenses"
        case .discretionarySpending: return "Needs vs Wants"
        case .emergencyEvent: return "Unexpected Event"
        case .completion: return "SURVIVE Summary"
        }
    }
}

public struct ScenarioObjective: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let title: String
    public var isCompleted: Bool

    public init(id: String, title: String, isCompleted: Bool = false) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
    }
}

public struct ScenarioNarrative: Codable, Equatable, Sendable {
    public let headline: String
    public let paragraphs: [String]
    public let coreQuestion: String

    public init(headline: String, paragraphs: [String], coreQuestion: String) {
        self.headline = headline
        self.paragraphs = paragraphs
        self.coreQuestion = coreQuestion
    }
}

/// Complete configuration for a playable SURVIVE scenario.
public struct SurviveScenario: Identifiable, Codable, Equatable, Sendable {
    public let scenarioID: String
    public let title: String
    public let narrative: ScenarioNarrative
    public let objectives: [ScenarioObjective]
    public let essentialDecisions: [FinancialDecision]
    public let discretionaryDecision: FinancialDecision
    public let emergencyEvent: FinancialEvent
    public let learningOutcomes: [String]

    public var id: String { scenarioID }
}

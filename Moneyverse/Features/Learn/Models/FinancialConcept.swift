import Foundation

public enum ConceptCategory: String, Codable, Equatable, CaseIterable, Identifiable, Sendable {
    case budgeting = "Budgeting"
    case savings = "Savings"
    case interestAndInflation = "Interest & Inflation"
    case debtAndNetWorth = "Debt & Net Worth"
    case financialSafety = "Financial Safety"

    public var id: String { rawValue }

    public var systemImage: String {
        switch self {
        case .budgeting: return "chart.pie.fill"
        case .savings: return "banknote.fill"
        case .interestAndInflation: return "percent"
        case .debtAndNetWorth: return "scale.3d"
        case .financialSafety: return "lock.shield.fill"
        }
    }
}

/// Canonical definition entry in the searchable Financial Concept Library.
public struct FinancialConcept: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let name: String
    public let category: ConceptCategory
    public let simpleDefinition: String
    public let detailedExplanation: String
    public let everydayExample: String
    public let commonMisunderstanding: String
    public let relatedWorld: WorldIdentifier
    public let relatedConceptIDs: [String]
    public let relatedLessonIDs: [String]
    public let keyTakeaway: String

    public init(
        id: String,
        name: String,
        category: ConceptCategory,
        simpleDefinition: String,
        detailedExplanation: String,
        everydayExample: String,
        commonMisunderstanding: String,
        relatedWorld: WorldIdentifier,
        relatedConceptIDs: [String] = [],
        relatedLessonIDs: [String] = [],
        keyTakeaway: String
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.simpleDefinition = simpleDefinition
        self.detailedExplanation = detailedExplanation
        self.everydayExample = everydayExample
        self.commonMisunderstanding = commonMisunderstanding
        self.relatedWorld = relatedWorld
        self.relatedConceptIDs = relatedConceptIDs
        self.relatedLessonIDs = relatedLessonIDs
        self.keyTakeaway = keyTakeaway
    }
}

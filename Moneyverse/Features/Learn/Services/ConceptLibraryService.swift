import Foundation

/// Search and relationship lookup service for the canonical Financial Concept Library.
public struct ConceptLibraryService: Sendable {
    private let concepts: [FinancialConcept]

    public init(concepts: [FinancialConcept] = FinancialConceptLibrary.allConcepts) {
        self.concepts = concepts
    }

    public func search(query: String, category: ConceptCategory? = nil) -> [FinancialConcept] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return concepts.filter { concept in
            if let category, concept.category != category {
                return false
            }
            guard !trimmed.isEmpty else { return true }
            return concept.name.lowercased().contains(trimmed)
                || concept.simpleDefinition.lowercased().contains(trimmed)
                || concept.detailedExplanation.lowercased().contains(trimmed)
        }
    }

    public func relatedConcepts(for concept: FinancialConcept) -> [FinancialConcept] {
        concept.relatedConceptIDs.compactMap { id in
            concepts.first { $0.id == id }
        }
    }
}

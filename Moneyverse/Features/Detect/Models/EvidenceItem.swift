import Foundation

public enum EvidenceCategory: String, Codable, Equatable, CaseIterable, Sendable {
    case sender = "Sender Identity"
    case link = "Link / Domain"
    case urgency = "Urgency & Pressure"
    case paymentRequest = "Payment Request"
    case claim = "Claim / Inconsistency"

    public var systemImage: String {
        switch self {
        case .sender: return "person.text.rectangle"
        case .link: return "link"
        case .urgency: return "clock.badge.exclamationmark"
        case .paymentRequest: return "indianrupeesign.circle"
        case .claim: return "doc.text.magnifyingglass"
        }
    }
}

public enum EvidenceRelevance: String, Codable, Equatable, Sendable {
    case relevant = "Key Evidence"
    case contextual = "Supporting Context"
    case irrelevant = "Benign / Non-Suspicious"
}

/// Inspectable clue inside a simulated message.
public struct EvidenceItem: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let category: EvidenceCategory
    public let displayTitle: String
    public let displayValue: String
    public let explanation: String
    public let whatToCheck: String
    public let relevance: EvidenceRelevance

    public init(
        id: String,
        category: EvidenceCategory,
        displayTitle: String,
        displayValue: String,
        explanation: String,
        whatToCheck: String,
        relevance: EvidenceRelevance
    ) {
        self.id = id
        self.category = category
        self.displayTitle = displayTitle
        self.displayValue = displayValue
        self.explanation = explanation
        self.whatToCheck = whatToCheck
        self.relevance = relevance
    }
}

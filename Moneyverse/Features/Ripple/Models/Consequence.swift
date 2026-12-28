import Foundation

public enum ConsequenceTiming: String, Codable, Equatable, Sendable {
    case immediate = "Immediate"
    case delayed = "Delayed"
    case crossWorld = "Cross-World"
}

public enum ConsequenceKind: String, Codable, Equatable, Sendable {
    case directFinancial = "Direct Financial"
    case derivedFinancial = "Derived Impact"
    case narrative = "Narrative"
    case educational = "Educational"
}

/// Deterministic consequence calculated from a decision and explicit scenario rules.
public struct RippleConsequence: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let sourceDecisionID: String
    public let timing: ConsequenceTiming
    public let kind: ConsequenceKind
    public let relatedWorld: WorldIdentifier
    public let targetWorld: WorldIdentifier?
    public let effectiveStepOffset: Int
    public let title: String
    public let explanation: String
    public let cashImpact: Money
    public let savingsImpact: Money
    public let debtImpact: Money
    public let stabilityImpact: Int

    public init(
        id: String,
        sourceDecisionID: String,
        timing: ConsequenceTiming,
        kind: ConsequenceKind,
        relatedWorld: WorldIdentifier,
        targetWorld: WorldIdentifier? = nil,
        effectiveStepOffset: Int = 0,
        title: String,
        explanation: String,
        cashImpact: Money = .zeroINR,
        savingsImpact: Money = .zeroINR,
        debtImpact: Money = .zeroINR,
        stabilityImpact: Int = 0
    ) {
        self.id = id
        self.sourceDecisionID = sourceDecisionID
        self.timing = timing
        self.kind = kind
        self.relatedWorld = relatedWorld
        self.targetWorld = targetWorld
        self.effectiveStepOffset = max(0, effectiveStepOffset)
        self.title = title
        self.explanation = explanation
        self.cashImpact = cashImpact
        self.savingsImpact = savingsImpact
        self.debtImpact = debtImpact
        self.stabilityImpact = stabilityImpact
    }
}

/// Explicit rule defining how a decision in one world produces delayed or cross-world effects.
public struct ConsequenceRule: Identifiable, Equatable, Sendable {
    public let id: String
    public let sourceWorld: WorldIdentifier
    public let targetWorld: WorldIdentifier
    public let timing: ConsequenceTiming
    public let title: String
    public let explanationTemplate: String
    public let stepOffset: Int
    public let matches: @Sendable (TimelineEvent) -> Bool

    public static func == (lhs: ConsequenceRule, rhs: ConsequenceRule) -> Bool {
        lhs.id == rhs.id
    }
}

import Foundation

/// Structured progressive-disclosure explanation shown after a DETECT investigation decision.
public struct RiskExplanation: Equatable, Sendable {
    public let resultHeadline: String
    public let isSafeOutcome: Bool
    public let warningSigns: [String]
    public let evidenceSummary: String
    public let potentialConsequences: [String]
    public let safeNextSteps: [String]
    public let keyTakeaway: String

    public init(
        resultHeadline: String,
        isSafeOutcome: Bool,
        warningSigns: [String],
        evidenceSummary: String,
        potentialConsequences: [String],
        safeNextSteps: [String],
        keyTakeaway: String
    ) {
        self.resultHeadline = resultHeadline
        self.isSafeOutcome = isSafeOutcome
        self.warningSigns = warningSigns
        self.evidenceSummary = evidenceSummary
        self.potentialConsequences = potentialConsequences
        self.safeNextSteps = safeNextSteps
        self.keyTakeaway = keyTakeaway
    }
}

import Foundation

/// Generates progressive-disclosure `RiskExplanation` feedback after a DETECT decision.
public struct RiskExplanationService: Sendable {
    public init() {}

    public func buildExplanation(
        for message: SuspiciousMessage,
        selectedResponse: DetectResponseType,
        isClassificationCorrect: Bool,
        relevantFound: Int,
        totalRelevant: Int
    ) -> RiskExplanation {
        let isSafe = message.recommendedResponses.contains(selectedResponse) ||
            (selectedResponse.isSafeAction && !message.expectedCategories.contains(.appearsLegitimate))

        let headline: String
        if !selectedResponse.isSafeAction {
            headline = "Unsafe Interaction (Simulated Risk)"
        } else if isSafe && isClassificationCorrect {
            headline = "Safe & Accurate Investigation"
        } else if isSafe {
            headline = "Safe Response — Review Classification"
        } else {
            headline = "Review Evidence Carefully"
        }

        let evidenceSummary = "You identified \(relevantFound) of \(max(1, totalRelevant)) key evidence indicator(s) in this message."

        return RiskExplanation(
            resultHeadline: headline,
            isSafeOutcome: selectedResponse.isSafeAction,
            warningSigns: message.warningSigns,
            evidenceSummary: evidenceSummary,
            potentialConsequences: message.potentialConsequences,
            safeNextSteps: message.safeNextSteps,
            keyTakeaway: message.educationalSummary
        )
    }
}

import Foundation

/// Selectable option within a `FinancialDecision`, carrying typed financial effects
/// and educational narrative metadata.
public struct DecisionOption: Identifiable, Codable, Equatable, Sendable {
    public let optionID: String
    public let title: String
    public let description: String
    public let effects: [DecisionEffect]
    public let consequenceDescription: String
    public let educationalLesson: String
    public let narrativeResponse: String
    public let riskLevel: DecisionRiskLevel
    public let isSoundFinancialChoice: Bool

    public var id: String { optionID }

    public init(
        optionID: String,
        title: String,
        description: String,
        effects: [DecisionEffect],
        consequenceDescription: String,
        educationalLesson: String,
        narrativeResponse: String = "",
        riskLevel: DecisionRiskLevel = .low,
        isSoundFinancialChoice: Bool = true
    ) {
        self.optionID = optionID
        self.title = title
        self.description = description
        self.effects = effects
        self.consequenceDescription = consequenceDescription
        self.educationalLesson = educationalLesson
        self.narrativeResponse = narrativeResponse.isEmpty ? consequenceDescription : narrativeResponse
        self.riskLevel = riskLevel
        self.isSoundFinancialChoice = isSoundFinancialChoice
    }
}

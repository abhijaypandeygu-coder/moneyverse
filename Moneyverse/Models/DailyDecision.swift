import Foundation

/// Illustrative daily financial prompt linking the Dashboard to a relevant MONEYVERSE world.
///
/// Exploring a Daily Decision never mutates `FinancialState` directly; actual state changes
/// occur only when a decision is submitted through the simulation engine.
public struct DailyDecision: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let situation: String
    public let prompt: String
    public let world: WorldIdentifier
    public let actionTitle: String
    public let isIllustrative: Bool

    public init(
        id: String,
        situation: String,
        prompt: String,
        world: WorldIdentifier,
        actionTitle: String = "Explore in World",
        isIllustrative: Bool = true
    ) {
        self.id = id
        self.situation = situation
        self.prompt = prompt
        self.world = world
        self.actionTitle = actionTitle
        self.isIllustrative = isIllustrative
    }

    public static let sampleSurvivePrompt = DailyDecision(
        id: "daily.survive.unexpected_expense",
        situation: "You have ₹2,000 left this month. An unexpected expense appears.",
        prompt: "What should you prioritize?",
        world: .survive,
        actionTitle: "Explore in SURVIVE",
        isIllustrative: true
    )
}

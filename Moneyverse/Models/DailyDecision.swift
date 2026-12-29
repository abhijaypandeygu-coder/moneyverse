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

    public static let sampleDetectPrompt = DailyDecision(
        id: "daily.detect.suspicious_message",
        situation: "You receive an urgent SMS claiming your account will be blocked in 2 hours unless you verify a link.",
        prompt: "How should you respond safely?",
        world: .detect,
        actionTitle: "Explore in DETECT",
        isIllustrative: true
    )

    public static let sampleSurvivePrompt: DailyDecision = sampleDetectPrompt
}

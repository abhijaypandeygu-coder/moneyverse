import Foundation

/// Represents a structured financial decision presented to the user in any MONEYVERSE world.
public struct FinancialDecision: Identifiable, Codable, Equatable, Sendable {
    public let decisionID: String
    public let scenarioID: String
    public let world: WorldIdentifier
    public let category: DecisionCategory
    public let title: String
    public let scenarioDescription: String
    public let characterOrEvent: String?
    public let options: [DecisionOption]
    public let allowReplay: Bool
    public let createdAt: Date

    public var id: String { decisionID }

    public init(
        decisionID: String,
        scenarioID: String,
        world: WorldIdentifier,
        category: DecisionCategory,
        title: String,
        scenarioDescription: String,
        characterOrEvent: String? = nil,
        options: [DecisionOption],
        allowReplay: Bool = false,
        createdAt: Date = Date()
    ) {
        self.decisionID = decisionID
        self.scenarioID = scenarioID
        self.world = world
        self.category = category
        self.title = title
        self.scenarioDescription = scenarioDescription
        self.characterOrEvent = characterOrEvent
        self.options = options
        self.allowReplay = allowReplay
        self.createdAt = createdAt
    }

    public func option(withID optionID: String) -> DecisionOption? {
        options.first { $0.optionID == optionID }
    }
}

import Foundation

/// Query parameters for retrieving filtered slices of decision history.
public struct DecisionHistoryQuery: Equatable, Sendable {
    public var world: WorldIdentifier?
    public var scenarioID: String?
    public var category: DecisionCategory?
    public var executionID: UUID?
    public var limit: Int?

    public init(
        world: WorldIdentifier? = nil,
        scenarioID: String? = nil,
        category: DecisionCategory? = nil,
        executionID: UUID? = nil,
        limit: Int? = nil
    ) {
        self.world = world
        self.scenarioID = scenarioID
        self.category = category
        self.executionID = executionID
        self.limit = limit
    }

    public static let all = DecisionHistoryQuery()
}

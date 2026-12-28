import Foundation

/// Represents a discrete achievement milestone in the user's MONEYVERSE journey.
public struct FinancialMilestone: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let description: String
    public let associatedWorld: WorldIdentifier?
    public var isCompleted: Bool
    public var completedAt: Date?

    public init(
        id: String,
        title: String,
        description: String,
        associatedWorld: WorldIdentifier? = nil,
        isCompleted: Bool = false,
        completedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.associatedWorld = associatedWorld
        self.isCompleted = isCompleted
        self.completedAt = completedAt
    }

    public static func defaultMilestones() -> [FinancialMilestone] {
        [
            FinancialMilestone(
                id: "milestone.first_thousand_saved",
                title: "First ₹1,000 Saved",
                description: "Set aside your first ₹1,000 in savings.",
                associatedWorld: .grow
            ),
            FinancialMilestone(
                id: "milestone.emergency_reserve",
                title: "Emergency Buffer Established",
                description: "Reach your ₹5,000 emergency reserve target.",
                associatedWorld: .survive
            ),
            FinancialMilestone(
                id: "milestone.first_scenario",
                title: "First Scenario Completed",
                description: "Complete your first financial simulation scenario.",
                associatedWorld: .survive
            ),
            FinancialMilestone(
                id: "milestone.first_scam",
                title: "Scam Spotter",
                description: "Successfully identify your first simulated scam.",
                associatedWorld: .detect
            ),
            FinancialMilestone(
                id: "milestone.first_world",
                title: "World Explorer",
                description: "Complete all scenarios in any one MONEYVERSE world.",
                associatedWorld: nil
            ),
            FinancialMilestone(
                id: "milestone.five_decisions",
                title: "Deliberate Decision Maker",
                description: "Complete five financial decisions across the simulation.",
                associatedWorld: nil
            ),
            FinancialMilestone(
                id: "milestone.first_ripple",
                title: "Ripple Observer",
                description: "Finish your first Ripple timeline comparison.",
                associatedWorld: .ripple
            )
        ]
    }
}

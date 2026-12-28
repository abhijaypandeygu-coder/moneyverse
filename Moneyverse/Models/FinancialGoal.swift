import Foundation

public enum GoalCategory: String, Codable, Equatable, CaseIterable, Sendable {
    case financial = "Financial"
    case learning = "Learning"
    case simulation = "Simulation"
    case milestone = "Milestone"
}

public enum GoalUnit: String, Codable, Equatable, Sendable {
    case currency
    case count
}

/// Measurable goal or simulation objective tracked across MONEYVERSE.
public struct FinancialGoal: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let description: String
    public let category: GoalCategory
    public let associatedWorld: WorldIdentifier?
    public let targetValue: Int64
    public var currentValue: Int64
    public let unit: GoalUnit
    public let learningOutcome: String?

    public init(
        id: String,
        title: String,
        description: String,
        category: GoalCategory,
        associatedWorld: WorldIdentifier? = nil,
        targetValue: Int64,
        currentValue: Int64 = 0,
        unit: GoalUnit = .count,
        learningOutcome: String? = nil
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.category = category
        self.associatedWorld = associatedWorld
        self.targetValue = max(1, targetValue)
        self.currentValue = max(0, currentValue)
        self.unit = unit
        self.learningOutcome = learningOutcome
    }

    public var isCompleted: Bool {
        currentValue >= targetValue
    }

    public var progressFraction: Double {
        min(max(0.0, Double(currentValue) / Double(targetValue)), 1.0)
    }

    public var remainingValue: Int64 {
        max(0, targetValue - currentValue)
    }

    public static func defaultGoals(configuration: SimulationConfiguration = .default) -> [FinancialGoal] {
        [
            FinancialGoal(
                id: "goal.first_savings",
                title: "First ₹1,000 Saved",
                description: "Move ₹1,000 from available cash into your savings reserve.",
                category: .financial,
                associatedWorld: .grow,
                targetValue: 1_000_00,
                currentValue: 0,
                unit: .currency,
                learningOutcome: "Separating savings from spending cash builds resilience."
            ),
            FinancialGoal(
                id: "goal.emergency_reserve",
                title: "Build an Emergency Reserve",
                description: "Accumulate ₹5,000 in dedicated savings to absorb unexpected shocks.",
                category: .financial,
                associatedWorld: .survive,
                targetValue: configuration.emergencyReserveTarget.minorUnits,
                currentValue: 0,
                unit: .currency,
                learningOutcome: "An emergency buffer prevents high-interest debt during crises."
            ),
            FinancialGoal(
                id: "goal.survive_intro",
                title: "Complete the SURVIVE Introduction",
                description: "Finish your first budgeting and unexpected-expense scenario.",
                category: .simulation,
                associatedWorld: .survive,
                targetValue: 1,
                currentValue: 0,
                unit: .count,
                learningOutcome: "Prioritizing essentials protects cash flow under pressure."
            ),
            FinancialGoal(
                id: "goal.detect_scam",
                title: "Investigate a Suspicious Message",
                description: "Identify your first simulated financial scam inside DETECT.",
                category: .learning,
                associatedWorld: .detect,
                targetValue: 1,
                currentValue: 0,
                unit: .count,
                learningOutcome: "Recognizing urgency and verification red flags prevents fraud loss."
            ),
            FinancialGoal(
                id: "goal.five_decisions",
                title: "Make Five Financial Decisions",
                description: "Evaluate trade-offs across five simulation choices.",
                category: .milestone,
                associatedWorld: nil,
                targetValue: 5,
                currentValue: 0,
                unit: .count,
                learningOutcome: "Every choice carries an opportunity cost."
            ),
            FinancialGoal(
                id: "goal.ripple_comparison",
                title: "Compare Two Alternative Futures",
                description: "Complete your first Ripple Effect timeline comparison.",
                category: .learning,
                associatedWorld: .ripple,
                targetValue: 1,
                currentValue: 0,
                unit: .count,
                learningOutcome: "Small present decisions compound into divergent long-term timelines."
            )
        ]
    }
}

import Foundation

/// Initial profile and isolated sample/demo factories (13.6).
/// Never overwrites real user simulation progress.
public enum SampleProfileFactory {
    public static func makeInitialState(
        configuration: SimulationConfiguration = .default,
        timestamp: Date = Date()
    ) -> FinancialState {
        FinancialState(
            availableCash: configuration.initialAvailableCash,
            savings: configuration.initialSavings,
            debt: configuration.initialDebt,
            income: configuration.initialIncome,
            expenses: configuration.initialExpenses,
            updatedAt: timestamp
        )
    }

    public static func makeInitialWorlds() -> [WorldProgress] {
        WorldProgress.initialWorlds()
    }
}

public struct DemoScenarioDescriptor: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let world: WorldIdentifier
    public let title: String
    public let difficulty: String
    public let isDemoOnly: Bool
}

public enum DemoScenarioCatalog {
    public static let all: [DemoScenarioDescriptor] = [
        // SURVIVE
        .init(id: "demo.survive.first_10k", world: .survive, title: "The First ₹10,000", difficulty: "beginner", isDemoOnly: true),
        .init(id: "demo.survive.unexpected_expense", world: .survive, title: "Unexpected Expense", difficulty: "beginner", isDemoOnly: true),
        .init(id: "demo.survive.needs_vs_wants", world: .survive, title: "Needs vs Wants", difficulty: "intermediate", isDemoOnly: true),
        // DETECT
        .init(id: "demo.detect.suspicious_reward", world: .detect, title: "Suspicious Reward Message", difficulty: "beginner", isDemoOnly: true),
        .init(id: "demo.detect.fake_investment", world: .detect, title: "Fake Investment Offer", difficulty: "intermediate", isDemoOnly: true),
        .init(id: "demo.detect.payment_verification", world: .detect, title: "Payment Request Verification", difficulty: "advanced", isDemoOnly: true),
        // GROW
        .init(id: "demo.grow.first_savings", world: .grow, title: "First Savings Decision", difficulty: "beginner", isDemoOnly: true),
        .init(id: "demo.grow.compound_interest", world: .grow, title: "Compound Interest Comparison", difficulty: "intermediate", isDemoOnly: true),
        .init(id: "demo.grow.inflation_power", world: .grow, title: "Inflation and Purchasing Power", difficulty: "advanced", isDemoOnly: true),
        // RIPPLE
        .init(id: "demo.ripple.alternative_spend", world: .ripple, title: "Alternative Spending Decision", difficulty: "beginner", isDemoOnly: true),
        .init(id: "demo.ripple.emergency_compare", world: .ripple, title: "Emergency Reserve Comparison", difficulty: "intermediate", isDemoOnly: true),
        .init(id: "demo.ripple.long_term", world: .ripple, title: "Long-Term Consequence", difficulty: "advanced", isDemoOnly: true)
    ]

    public static func scenarios(for world: WorldIdentifier) -> [DemoScenarioDescriptor] {
        all.filter { $0.world == world }
    }
}

/// Reusable test fixtures isolated strictly from production user storage.
public enum PersistenceTestFixtures {
    public static func validFinancialRecord(
        cashRupees: Int64 = 10_000,
        savingsRupees: Int64 = 0,
        debtRupees: Int64 = 0,
        revision: Int = 1
    ) -> PersistedFinancialStateRecord {
        let state = FinancialState(
            availableCash: Money(rupees: cashRupees),
            savings: Money(rupees: savingsRupees),
            debt: Money(rupees: debtRupees),
            income: .zeroINR,
            expenses: .zeroINR
        )
        return PersistedFinancialStateRecord(from: state, revision: revision, decisionHistoryCount: revision)
    }

    public static func invalidNegativeCashRecord() -> PersistedFinancialStateRecord {
        let state = FinancialState(
            availableCash: Money(minorUnits: -500),
            savings: .zeroINR,
            debt: .zeroINR,
            income: .zeroINR,
            expenses: .zeroINR
        )
        return PersistedFinancialStateRecord(from: state, revision: 1, decisionHistoryCount: 0)
    }

    public static func validScenarioJSON(schemaVersion: Int = 1) throws -> Data {
        let pkg = ScenarioJSONPackage(
            schemaVersion: schemaVersion,
            contentVersion: 1,
            minAppVersion: "1.0",
            scenarioID: "fixture.survive.01",
            title: "Fixture Scenario",
            world: .survive,
            difficulty: "beginner",
            characterIDs: ["char.mentor"],
            eventIDs: ["evt.start", "evt.end"],
            startEventID: "evt.start",
            nextEventDestinations: ["evt.end"],
            learningObjectives: ["Understand emergency reserves."]
        )
        return try JSONCodecFactory.makeEncoder().encode(pkg)
    }

    public static var malformedJSON: Data {
        Data("{ not valid json ".utf8)
    }
}

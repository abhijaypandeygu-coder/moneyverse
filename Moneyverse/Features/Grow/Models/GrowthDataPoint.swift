import Foundation

/// Yearly data point used in Swift Charts growth, comparison, and breakdown visualizations.
public struct GrowthDataPoint: Identifiable, Equatable, Sendable {
    public let id: String
    public let year: Int
    public let principal: Money
    public let totalContributions: Money
    public let interestEarned: Money
    public let nominalBalance: Money
    public let realBalance: Money
    public let scenarioLabel: String

    public init(
        year: Int,
        principal: Money,
        totalContributions: Money,
        interestEarned: Money,
        nominalBalance: Money,
        realBalance: Money,
        scenarioLabel: String = "Projection"
    ) {
        self.id = "\(scenarioLabel)-\(year)"
        self.year = year
        self.principal = principal
        self.totalContributions = totalContributions
        self.interestEarned = interestEarned
        self.nominalBalance = nominalBalance
        self.realBalance = realBalance
        self.scenarioLabel = scenarioLabel
    }
}

/// Complete illustrative timeline projection.
public struct InvestmentProjection: Equatable, Sendable {
    public let startingBalance: Money
    public let totalContributions: Money
    public let totalGrowthEarned: Money
    public let finalNominalBalance: Money
    public let finalRealBalance: Money
    public let dataPoints: [GrowthDataPoint]
    public let milestonePoints: [GrowthDataPoint]
    public let assumptionsSummary: String
}

/// Named growth scenario for side-by-side comparison.
public struct GrowthScenario: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public var name: String
    public var configuration: ContributionConfiguration

    public init(
        id: String = UUID().uuidString,
        name: String,
        configuration: ContributionConfiguration
    ) {
        self.id = id
        self.name = name
        self.configuration = configuration
    }
}

/// Side-by-side comparison output between Scenario A and Scenario B.
public struct GrowthComparison: Equatable, Sendable {
    public let scenarioA: GrowthScenario
    public let scenarioB: GrowthScenario
    public let projectionA: InvestmentProjection
    public let projectionB: InvestmentProjection
    public let nominalDifference: Money
    public let realDifference: Money
    public let differingParameters: [String]
}

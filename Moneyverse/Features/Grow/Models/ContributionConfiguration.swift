import Foundation

/// Input assumptions for periodic investment timeline projections.
public struct ContributionConfiguration: Codable, Equatable, Sendable {
    public var initialInvestment: Money
    public var periodicContribution: Money
    public var contributionFrequency: ContributionFrequency
    public var contributionTiming: ContributionTiming
    public var years: Int
    public var illustrativeAnnualReturnPercent: Decimal
    public var compoundingFrequency: CompoundingFrequency
    public var annualInflationPercent: Decimal

    public init(
        initialInvestment: Money = Money(rupees: 5_000),
        periodicContribution: Money = Money(rupees: 1_000),
        contributionFrequency: ContributionFrequency = .monthly,
        contributionTiming: ContributionTiming = .endOfPeriod,
        years: Int = 10,
        illustrativeAnnualReturnPercent: Decimal = 8,
        compoundingFrequency: CompoundingFrequency = .monthly,
        annualInflationPercent: Decimal = 5
    ) {
        self.initialInvestment = initialInvestment
        self.periodicContribution = periodicContribution
        self.contributionFrequency = contributionFrequency
        self.contributionTiming = contributionTiming
        self.years = max(0, years)
        self.illustrativeAnnualReturnPercent = max(0, illustrativeAnnualReturnPercent)
        self.compoundingFrequency = compoundingFrequency
        self.annualInflationPercent = max(0, annualInflationPercent)
    }
}

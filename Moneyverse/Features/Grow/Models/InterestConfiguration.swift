import Foundation

/// Input assumptions for comparing Simple vs Compound interest.
public struct InterestConfiguration: Codable, Equatable, Sendable {
    public var principal: Money
    public var annualRatePercent: Decimal
    public var years: Int
    public var compoundingFrequency: CompoundingFrequency

    public init(
        principal: Money = Money(rupees: 10_000),
        annualRatePercent: Decimal = 8,
        years: Int = 10,
        compoundingFrequency: CompoundingFrequency = .monthly
    ) {
        self.principal = principal
        self.annualRatePercent = max(0, annualRatePercent)
        self.years = max(0, years)
        self.compoundingFrequency = compoundingFrequency
    }
}

/// Output of comparing Simple vs Compound interest under identical assumptions.
public struct InterestComparisonResult: Equatable, Sendable {
    public let simpleFinalBalance: Money
    public let simpleInterestEarned: Money
    public let compoundFinalBalance: Money
    public let compoundInterestEarned: Money
    public let differenceInBalance: Money
    public let differenceInInterest: Money
    public let effectiveAnnualRatePercent: Decimal
}

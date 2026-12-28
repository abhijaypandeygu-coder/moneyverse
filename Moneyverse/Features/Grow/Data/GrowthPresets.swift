import Foundation

/// Curated, clearly labeled illustrative presets for GROW simulations.
public enum GrowthPresets {
    public static let timeHorizons: [Int] = [1, 3, 5, 10, 15, 20, 30]
    public static let inflationRates: [Decimal] = [2, 4, 6, 8]

    public static let illustrativeReturnRates: [(label: String, rate: Decimal)] = [
        ("Conservative (6%)", 6),
        ("Moderate (9%)", 9),
        ("Higher (12%)", 12)
    ]

    public static let savingStrategies: [SavingsStrategyComparison] = [
        SavingsStrategyComparison(
            id: "small",
            title: "Small Regular Saving",
            amount: Money(rupees: 500),
            cadenceDescription: "Low immediate cash impact, steady habit",
            stabilityNote: "Builds discipline without straining monthly liquidity.",
            flexibilityNote: "Keeps most cash liquid for immediate expenses."
        ),
        SavingsStrategyComparison(
            id: "moderate",
            title: "Moderate Balanced Saving",
            amount: Money(rupees: 1_500),
            cadenceDescription: "Balanced buffer + compounding base",
            stabilityNote: "Accelerates emergency reserve readiness.",
            flexibilityNote: "Preserves healthy day-to-day cash buffer."
        ),
        SavingsStrategyComparison(
            id: "large",
            title: "Accelerated Saving",
            amount: Money(rupees: 3_000),
            cadenceDescription: "Strongest reserve growth, tighter cash",
            stabilityNote: "Maximizes resilience and compounding principal.",
            flexibilityNote: "Requires disciplined discretionary spending."
        )
    ]

    public static let defaultScenarioA = GrowthScenario(
        id: "scenario.a",
        name: "Scenario A (Steady)",
        configuration: ContributionConfiguration(
            initialInvestment: Money(rupees: 5_000),
            periodicContribution: Money(rupees: 1_000),
            contributionFrequency: .monthly,
            contributionTiming: .endOfPeriod,
            years: 10,
            illustrativeAnnualReturnPercent: 8,
            compoundingFrequency: .monthly,
            annualInflationPercent: 5
        )
    )

    public static let defaultScenarioB = GrowthScenario(
        id: "scenario.b",
        name: "Scenario B (Higher Contribution)",
        configuration: ContributionConfiguration(
            initialInvestment: Money(rupees: 5_000),
            periodicContribution: Money(rupees: 2_000),
            contributionFrequency: .monthly,
            contributionTiming: .endOfPeriod,
            years: 10,
            illustrativeAnnualReturnPercent: 8,
            compoundingFrequency: .monthly,
            annualInflationPercent: 5
        )
    )
}

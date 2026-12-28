import Foundation

/// Configurable starting values and rules for the MONEYVERSE financial simulation.
public struct SimulationConfiguration: Codable, Equatable, Sendable {
    public let currencyCode: String
    public let initialAvailableCash: Money
    public let initialSavings: Money
    public let initialDebt: Money
    public let initialIncome: Money
    public let initialExpenses: Money
    public let emergencyReserveTarget: Money

    public init(
        currencyCode: String = "INR",
        initialAvailableCash: Money = Money(rupees: 10_000),
        initialSavings: Money = Money(rupees: 0),
        initialDebt: Money = Money(rupees: 0),
        initialIncome: Money = Money(rupees: 0),
        initialExpenses: Money = Money(rupees: 0),
        emergencyReserveTarget: Money = Money(rupees: 5_000)
    ) {
        self.currencyCode = currencyCode
        self.initialAvailableCash = initialAvailableCash
        self.initialSavings = initialSavings
        self.initialDebt = initialDebt
        self.initialIncome = initialIncome
        self.initialExpenses = initialExpenses
        self.emergencyReserveTarget = emergencyReserveTarget
    }

    public static let `default` = SimulationConfiguration()
}

/// Alias aligning Module 4 `FinancialConfiguration` references with `SimulationConfiguration`.
public typealias FinancialConfiguration = SimulationConfiguration

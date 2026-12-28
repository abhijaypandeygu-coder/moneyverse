import Foundation

/// Core financial state of the user's simulated MONEYVERSE profile.
///
/// Net Worth is derived deterministically as `totalAssets - totalLiabilities`,
/// where `totalAssets = availableCash + savings` and `totalLiabilities = debt`.
public struct FinancialState: Codable, Equatable, Sendable {
    public var availableCash: Money
    public var savings: Money
    public var debt: Money
    public var income: Money
    public var expenses: Money

    public var previousAvailableCash: Money?
    public var previousSavings: Money?
    public var previousDebt: Money?
    public var updatedAt: Date

    public init(
        availableCash: Money,
        savings: Money,
        debt: Money,
        income: Money,
        expenses: Money,
        previousAvailableCash: Money? = nil,
        previousSavings: Money? = nil,
        previousDebt: Money? = nil,
        updatedAt: Date = Date()
    ) {
        self.availableCash = availableCash
        self.savings = savings
        self.debt = debt
        self.income = income
        self.expenses = expenses
        self.previousAvailableCash = previousAvailableCash
        self.previousSavings = previousSavings
        self.previousDebt = previousDebt
        self.updatedAt = updatedAt
    }

    public static func initial(
        from configuration: SimulationConfiguration = .default,
        date: Date = Date()
    ) -> FinancialState {
        FinancialState(
            availableCash: configuration.initialAvailableCash,
            savings: configuration.initialSavings,
            debt: configuration.initialDebt,
            income: configuration.initialIncome,
            expenses: configuration.initialExpenses,
            updatedAt: date
        )
    }

    public var totalAssets: Money {
        availableCash + savings
    }

    public var totalLiabilities: Money {
        debt
    }

    public var netWorth: Money {
        totalAssets - totalLiabilities
    }
}

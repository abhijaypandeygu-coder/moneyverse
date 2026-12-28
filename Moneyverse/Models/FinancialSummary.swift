import Foundation

/// Presentation-ready summary derived from `FinancialState` by `FinancialSummaryService`.
public struct FinancialSummary: Equatable, Sendable {
    public enum DebtStatus: String, Equatable, Sendable {
        case none = "No Debt"
        case manageable = "Manageable"
        case elevated = "Elevated"
        case critical = "High Burden"
    }

    public let availableCash: Money
    public let initialBalance: Money
    public let cashDelta: Money?
    public let savings: Money
    public let savingsTarget: Money
    public let savingsProgress: Double
    public let savingsDelta: Money?
    public let debt: Money
    public let debtStatus: DebtStatus
    public let debtDelta: Money?
    public let totalAssets: Money
    public let totalLiabilities: Money
    public let netWorth: Money
    public let recentMovementSummary: String?

    public init(
        availableCash: Money,
        initialBalance: Money,
        cashDelta: Money?,
        savings: Money,
        savingsTarget: Money,
        savingsProgress: Double,
        savingsDelta: Money?,
        debt: Money,
        debtStatus: DebtStatus,
        debtDelta: Money?,
        totalAssets: Money,
        totalLiabilities: Money,
        netWorth: Money,
        recentMovementSummary: String?
    ) {
        self.availableCash = availableCash
        self.initialBalance = initialBalance
        self.cashDelta = cashDelta
        self.savings = savings
        self.savingsTarget = savingsTarget
        self.savingsProgress = savingsProgress
        self.savingsDelta = savingsDelta
        self.debt = debt
        self.debtStatus = debtStatus
        self.debtDelta = debtDelta
        self.totalAssets = totalAssets
        self.totalLiabilities = totalLiabilities
        self.netWorth = netWorth
        self.recentMovementSummary = recentMovementSummary
    }
}

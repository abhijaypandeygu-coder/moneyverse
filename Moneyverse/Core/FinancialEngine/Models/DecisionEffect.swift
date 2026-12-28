import Foundation

/// Typed financial operations applied atomically by the `DecisionEngine`.
public enum DecisionEffect: Codable, Equatable, Sendable {
    case increaseCash(Money)
    case decreaseCash(Money)
    case increaseSavings(Money)
    case decreaseSavings(Money)
    case increaseDebt(Money)
    case decreaseDebt(Money)
    case recordIncome(Money)
    case recordExpense(Money)
    case transferCashToSavings(Money)
    case transferSavingsToCash(Money)
    /// Explicit debt repayment funded from cash (decreases both cash and debt atomically).
    case repayDebtFromCash(Money)
    /// Explicit interest charge on outstanding debt (increases debt).
    case applyDebtInterest(Money)
}

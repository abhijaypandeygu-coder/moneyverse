import Foundation

public enum ExpensePriority: String, Codable, Equatable, Sendable {
    case essential = "Essential"
    case discretionary = "Discretionary"
}

public enum ExpensePaymentStatus: String, Codable, Equatable, Sendable {
    case pending = "Pending"
    case paid = "Paid"
    case deferred = "Deferred"
}

/// Represents an essential monthly obligation in SURVIVE.
public struct EssentialExpense: Identifiable, Codable, Equatable, Sendable {
    public let expenseID: String
    public let category: BudgetCategory
    public let title: String
    public let description: String
    public let baseAmount: Money
    public let priority: ExpensePriority
    public var paymentStatus: ExpensePaymentStatus
    public let decisionID: String

    public var id: String { expenseID }

    public init(
        expenseID: String,
        category: BudgetCategory,
        title: String,
        description: String,
        baseAmount: Money,
        priority: ExpensePriority = .essential,
        paymentStatus: ExpensePaymentStatus = .pending,
        decisionID: String
    ) {
        self.expenseID = expenseID
        self.category = category
        self.title = title
        self.description = description
        self.baseAmount = baseAmount
        self.priority = priority
        self.paymentStatus = paymentStatus
        self.decisionID = decisionID
    }
}

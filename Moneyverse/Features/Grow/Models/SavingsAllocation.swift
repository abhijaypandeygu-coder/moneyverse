import Foundation

/// Record of a confirmed cash-to-savings transfer executed through Module 4.
public struct SavingsAllocationRecord: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let amount: Money
    public let resultingSavings: Money
    public let timestamp: Date

    public init(
        id: UUID = UUID(),
        amount: Money,
        resultingSavings: Money,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.amount = amount
        self.resultingSavings = resultingSavings
        self.timestamp = timestamp
    }
}

/// Illustrative saving strategy option for comparing saving habits.
public struct SavingsStrategyComparison: Identifiable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let amount: Money
    public let cadenceDescription: String
    public let stabilityNote: String
    public let flexibilityNote: String
}

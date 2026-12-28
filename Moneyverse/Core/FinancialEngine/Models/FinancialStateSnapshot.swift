import Foundation

/// Immutable point-in-time snapshot of a `FinancialState` and its stability score.
/// Used for atomic before-and-after decision tracking and future Ripple timeline reconstruction.
public struct FinancialStateSnapshot: Codable, Equatable, Sendable {
    public let cashBalance: Money
    public let savingsBalance: Money
    public let debtBalance: Money
    public let totalAssets: Money
    public let totalLiabilities: Money
    public let netWorth: Money
    public let stabilityScore: Int
    public let timestamp: Date

    public init(
        state: FinancialState,
        stabilityScore: Int,
        timestamp: Date = Date()
    ) {
        self.cashBalance = state.availableCash
        self.savingsBalance = state.savings
        self.debtBalance = state.debt
        self.totalAssets = state.totalAssets
        self.totalLiabilities = state.totalLiabilities
        self.netWorth = state.netWorth
        self.stabilityScore = min(max(0, stabilityScore), 100)
        self.timestamp = timestamp
    }
}

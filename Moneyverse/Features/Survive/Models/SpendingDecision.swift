import Foundation

/// Explains what an amount spent on a discretionary want could otherwise accomplish.
public struct OpportunityCost: Equatable, Sendable {
    public let purchaseAmount: Money
    public let emergencyReserveImpact: String
    public let essentialCoverageComparison: String
    public let debtImpactNote: String

    public init(
        purchaseAmount: Money,
        emergencyReserveImpact: String,
        essentialCoverageComparison: String,
        debtImpactNote: String
    ) {
        self.purchaseAmount = purchaseAmount
        self.emergencyReserveImpact = emergencyReserveImpact
        self.essentialCoverageComparison = essentialCoverageComparison
        self.debtImpactNote = debtImpactNote
    }
}

/// Needs-versus-wants discretionary decision metadata pairing with Module 4 `FinancialDecision`.
public struct SpendingDecision: Identifiable, Equatable, Sendable {
    public let id: String
    public let purchaseTitle: String
    public let purchaseAmount: Money
    public let reasonForPurchase: String
    public let decision: FinancialDecision

    public init(
        id: String,
        purchaseTitle: String,
        purchaseAmount: Money,
        reasonForPurchase: String,
        decision: FinancialDecision
    ) {
        self.id = id
        self.purchaseTitle = purchaseTitle
        self.purchaseAmount = purchaseAmount
        self.reasonForPurchase = reasonForPurchase
        self.decision = decision
    }
}

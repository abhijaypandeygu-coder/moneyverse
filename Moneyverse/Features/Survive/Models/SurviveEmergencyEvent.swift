import Foundation

public enum EmergencySeverity: String, Codable, Equatable, Sendable {
    case moderate = "Moderate"
    case urgent = "Urgent"
    case critical = "Critical"
}

/// SURVIVE-specific presentation wrapper around a Module 4 `FinancialEvent`.
public struct SurviveEmergencyEvent: Identifiable, Equatable, Sendable {
    public let event: FinancialEvent
    public let expenseAmount: Money
    public let severity: EmergencySeverity

    public var id: String { event.eventID }

    public init(
        event: FinancialEvent,
        expenseAmount: Money,
        severity: EmergencySeverity
    ) {
        self.event = event
        self.expenseAmount = expenseAmount
        self.severity = severity
    }
}

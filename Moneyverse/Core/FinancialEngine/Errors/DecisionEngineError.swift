import Foundation

/// Typed errors thrown by `DecisionEngine`.
public enum DecisionEngineError: LocalizedError, Equatable, Sendable {
    case unknownDecision(String)
    case unknownOption(optionID: String, decisionID: String)
    case duplicateExecution(UUID)
    case decisionAlreadyProcessed(String)
    case validationFailed(FinancialValidationError)
    case moneyError(MoneyError)

    public var errorDescription: String? {
        switch self {
        case .unknownDecision(let id):
            return "Unknown decision identifier: \(id)."
        case .unknownOption(let optionID, let decisionID):
            return "Option '\(optionID)' does not belong to decision '\(decisionID)'."
        case .duplicateExecution(let executionID):
            return "Execution '\(executionID.uuidString)' has already been processed."
        case .decisionAlreadyProcessed(let decisionID):
            return "Decision '\(decisionID)' has already been completed."
        case .validationFailed(let error):
            return error.localizedDescription
        case .moneyError(let error):
            return error.localizedDescription
        }
    }
}

import Foundation
import Observation

/// ViewModel for unexpected emergency events, shortfall explanations, and Module 4 resolution.
@MainActor
@Observable
public final class EmergencyEventViewModel {
    public let emergencyEvent: SurviveEmergencyEvent
    public var selectedOptionID: String?
    public var errorMessage: String?

    public init(emergencyEvent: SurviveEmergencyEvent) {
        self.emergencyEvent = emergencyEvent
    }

    public var selectedOption: DecisionOption? {
        guard let selectedOptionID else { return nil }
        return emergencyEvent.event.resolutionOptions.first { $0.optionID == selectedOptionID }
    }

    public func shortfall(for state: FinancialState) -> Money? {
        let totalAvailable = state.availableCash + state.savings
        guard totalAvailable < emergencyEvent.expenseAmount else {
            return nil
        }
        return emergencyEvent.expenseAmount - totalAvailable
    }

    public func canCoverWithCash(_ state: FinancialState) -> Bool {
        state.availableCash >= emergencyEvent.expenseAmount
    }

    public func canCoverWithSavings(_ state: FinancialState) -> Bool {
        state.savings >= emergencyEvent.expenseAmount
    }
}

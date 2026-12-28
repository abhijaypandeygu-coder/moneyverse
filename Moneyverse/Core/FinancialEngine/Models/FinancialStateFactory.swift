import Foundation

/// Factory for creating validated initial `FinancialState` instances from `SimulationConfiguration`.
public enum FinancialStateFactory {
    public static func makeInitialState(
        configuration: SimulationConfiguration = .default,
        date: Date = Date()
    ) -> FinancialState {
        FinancialState.initial(from: configuration, date: date)
    }
}

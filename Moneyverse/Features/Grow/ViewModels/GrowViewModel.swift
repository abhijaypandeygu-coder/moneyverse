import Foundation
import Observation

public enum GrowStep: Int, Equatable, CaseIterable, Sendable {
    case introduction = 0
    case savings = 1
    case compoundInterest = 2
    case timeline = 3
    case inflation = 4
    case comparison = 5
    case completion = 6

    public var title: String {
        switch self {
        case .introduction: return "GROW Laboratory"
        case .savings: return "Savings System"
        case .compoundInterest: return "Compound Interest"
        case .timeline: return "Investment Timeline"
        case .inflation: return "Inflation Simulator"
        case .comparison: return "Scenario Comparison"
        case .completion: return "GROW Summary"
        }
    }
}

/// Master ViewModel for World 03 — GROW.
@MainActor
@Observable
public final class GrowViewModel {
    public var currentStep: GrowStep
    public var savingsViewModel: SavingsViewModel
    public var simulationViewModel: GrowthSimulationViewModel
    public var comparisonViewModel: ScenarioComparisonViewModel

    private let financialStateService: FinancialStateService
    private let savingsService: SavingsService
    private let onReturnToDashboard: () -> Void

    public init(
        financialStateService: FinancialStateService,
        savingsService: SavingsService? = nil,
        onReturnToDashboard: @escaping () -> Void
    ) {
        let resolvedSavings = savingsService ?? SavingsService()
        self.financialStateService = financialStateService
        self.savingsService = resolvedSavings
        self.onReturnToDashboard = onReturnToDashboard

        self.currentStep = resolvedSavings.isGrowCompleted() ? .completion : .introduction
        self.savingsViewModel = SavingsViewModel(
            financialStateService: financialStateService,
            savingsService: resolvedSavings
        )
        self.simulationViewModel = GrowthSimulationViewModel()
        self.comparisonViewModel = ScenarioComparisonViewModel()
    }

    public var progressFraction: Double {
        Double(currentStep.rawValue) / Double(GrowStep.allCases.count - 1)
    }

    public var currentState: FinancialState {
        financialStateService.currentFinancialState()
    }

    public func advanceStep() {
        guard let next = GrowStep(rawValue: currentStep.rawValue + 1) else { return }
        if next == .completion {
            savingsService.markGrowCompleted(in: financialStateService)
        }
        currentStep = next
    }

    public func goToStep(_ step: GrowStep) {
        if step == .completion {
            savingsService.markGrowCompleted(in: financialStateService)
        }
        currentStep = step
    }

    public func returnToDashboard() {
        onReturnToDashboard()
    }
}

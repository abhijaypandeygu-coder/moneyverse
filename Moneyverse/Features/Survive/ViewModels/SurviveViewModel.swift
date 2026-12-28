import Foundation
import Observation

/// Master ViewModel orchestrating the continuous 9-stage SURVIVE journey.
///
/// Every financial mutation executes exclusively through Module 4's `FinancialStateService`.
@MainActor
@Observable
public final class SurviveViewModel {
    public let scenario: SurviveScenario

    public private(set) var currentStep: SurviveStep
    public private(set) var essentialExpenseIndex: Int
    public private(set) var completedDecisionIDs: Set<String>
    public private(set) var activeConsequence: SurviveConsequence?
    public private(set) var errorMessage: String?

    public var selectedEssentialOptionID: String?
    public var budgetViewModel: BudgetAllocationViewModel
    public var spendingViewModel: SpendingDecisionViewModel
    public var emergencyViewModel: EmergencyEventViewModel

    private let financialStateService: FinancialStateService
    private let progressService: SurviveProgressService
    private let expenseService: ExpenseManagementService
    private let onReturnToDashboard: () -> Void

    public init(
        financialStateService: FinancialStateService,
        repository: SurviveScenarioRepository? = nil,
        progressService: SurviveProgressService? = nil,
        expenseService: ExpenseManagementService = ExpenseManagementService(),
        onReturnToDashboard: @escaping () -> Void
    ) {
        let resolvedRepository = repository ?? SurviveScenarioRepository()
        let resolvedProgressService = progressService ?? SurviveProgressService()
        self.financialStateService = financialStateService
        self.progressService = resolvedProgressService
        self.expenseService = expenseService
        self.onReturnToDashboard = onReturnToDashboard

        let loadedScenario = resolvedRepository.loadPrimaryScenario()
        self.scenario = loadedScenario
        resolvedRepository.registerScenario(loadedScenario, with: financialStateService)

        let saved = resolvedProgressService.loadProgress()
        self.currentStep = saved?.currentStep ?? .introduction
        self.essentialExpenseIndex = min(
            saved?.essentialExpenseIndex ?? 0,
            max(0, loadedScenario.essentialDecisions.count - 1)
        )
        self.completedDecisionIDs = Set(saved?.completedDecisionIDs ?? [])

        let currentState = financialStateService.currentFinancialState()
        self.budgetViewModel = BudgetAllocationViewModel(
            availableCash: currentState.availableCash,
            existingPlan: saved?.budgetPlan
        )
        self.spendingViewModel = SpendingDecisionViewModel(
            decision: loadedScenario.discretionaryDecision,
            currentState: currentState,
            configuration: financialStateService.store.configuration
        )
        self.emergencyViewModel = EmergencyEventViewModel(
            emergencyEvent: SurviveEmergencyEvent(
                event: loadedScenario.emergencyEvent,
                expenseAmount: Money(rupees: 1_500),
                severity: .urgent
            )
        )
    }

    // MARK: - Derived State

    public var currentState: FinancialState {
        financialStateService.currentFinancialState()
    }

    public var currentStability: FinancialStability {
        financialStateService.calculateStability()
    }

    public var currentBudgetStatus: BudgetStatus {
        expenseService.evaluateBudgetStatus(state: currentState, plan: budgetViewModel.plan)
    }

    public var currentEssentialDecision: FinancialDecision? {
        guard essentialExpenseIndex < scenario.essentialDecisions.count else { return nil }
        return scenario.essentialDecisions[essentialExpenseIndex]
    }

    public var objectives: [ScenarioObjective] {
        scenario.objectives.map { objective in
            var copy = objective
            switch objective.id {
            case "obj.budget":
                copy.isCompleted = currentStep.rawValue > SurviveStep.budgetAllocation.rawValue
            case "obj.essentials":
                copy.isCompleted = currentStep.rawValue > SurviveStep.essentialExpenses.rawValue
            case "obj.wants":
                copy.isCompleted = currentStep.rawValue > SurviveStep.discretionarySpending.rawValue
            case "obj.emergency":
                copy.isCompleted = currentStep == .completion
            case "obj.finish":
                copy.isCompleted = currentStep == .completion
            default:
                break
            }
            return copy
        }
    }

    public var stepProgressFraction: Double {
        Double(currentStep.rawValue) / Double(SurviveStep.allCases.count - 1)
    }

    // MARK: - Journey Actions

    public func startScenario() {
        errorMessage = nil
        currentStep = .budgetAllocation
        persistProgress()
    }

    public func commitBudgetPlan() {
        guard let confirmedPlan = budgetViewModel.confirmPlan() else { return }
        errorMessage = nil

        let reserveAmount = confirmedPlan.amount(for: .emergencyReserve)
        if reserveAmount.isPositive && currentState.savings.isZero {
            do {
                try financialStateService.transferCashToSavings(reserveAmount)
            } catch {
                errorMessage = error.localizedDescription
                return
            }
        }

        currentStep = .essentialExpenses
        persistProgress()
    }

    public func submitEssentialDecision() {
        guard let decision = currentEssentialDecision,
              let optionID = selectedEssentialOptionID else {
            return
        }
        execute(decision: decision, optionID: optionID) {
            if essentialExpenseIndex + 1 < scenario.essentialDecisions.count {
                essentialExpenseIndex += 1
                selectedEssentialOptionID = nil
            } else {
                spendingViewModel = SpendingDecisionViewModel(
                    decision: scenario.discretionaryDecision,
                    currentState: currentState,
                    configuration: financialStateService.store.configuration
                )
                currentStep = .discretionarySpending
            }
        }
    }

    public func submitDiscretionaryDecision() {
        guard let optionID = spendingViewModel.selectedOptionID else { return }
        execute(decision: scenario.discretionaryDecision, optionID: optionID) {
            _ = financialStateService.eventEngine.evaluateTriggers(
                for: financialStateService.store.profile,
                instructionID: "survive_mid_month_shock"
            )
            currentStep = .emergencyEvent
        }
    }

    public func submitEmergencyResolution() {
        guard let optionID = emergencyViewModel.selectedOptionID else { return }
        errorMessage = nil

        do {
            let resolution = try financialStateService.applyFinancialEvent(
                eventID: scenario.emergencyEvent.eventID,
                optionID: optionID
            )
            if let outcome = resolution.outcome {
                let optionTitle = scenario.emergencyEvent.resolutionOptions
                    .first(where: { $0.optionID == optionID })?.title ?? optionID
                activeConsequence = makeConsequence(
                    title: scenario.emergencyEvent.title,
                    optionTitle: optionTitle,
                    outcome: outcome
                )
            }
            progressService.recordScenarioProgress(
                in: financialStateService.store,
                completedScenarios: 3,
                markWorldCompleted: true
            )
            currentStep = .completion
            persistProgress()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    public func dismissConsequence() {
        activeConsequence = nil
    }

    public func returnToDashboard() {
        onReturnToDashboard()
    }

    public func restartSurviveScenario() {
        progressService.clearProgress()
        activeConsequence = nil
        errorMessage = nil
        selectedEssentialOptionID = nil
        essentialExpenseIndex = 0
        completedDecisionIDs.removeAll()
        currentStep = .introduction
        budgetViewModel = BudgetAllocationViewModel(
            availableCash: financialStateService.currentFinancialState().availableCash
        )
    }

    // MARK: - Helpers

    private func execute(
        decision: FinancialDecision,
        optionID: String,
        onSuccess: () -> Void
    ) {
        errorMessage = nil
        let request = DecisionExecutionRequest(
            decisionID: decision.decisionID,
            optionID: optionID
        )

        do {
            let outcome = try financialStateService.executeDecision(request)
            completedDecisionIDs.insert(decision.decisionID)
            let optionTitle = decision.option(withID: optionID)?.title ?? optionID
            activeConsequence = makeConsequence(
                title: decision.title,
                optionTitle: optionTitle,
                outcome: outcome
            )
            onSuccess()
            persistProgress()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func makeConsequence(
        title: String,
        optionTitle: String,
        outcome: DecisionOutcome
    ) -> SurviveConsequence {
        let stability = currentStability
        return SurviveConsequence(
            decisionTitle: title,
            selectedOptionTitle: optionTitle,
            outcome: outcome,
            budgetStatus: currentBudgetStatus,
            stabilityFactors: stability.positiveFactors + stability.negativeFactors
        )
    }

    private func persistProgress() {
        let snapshot = SurviveProgressSnapshot(
            currentStep: currentStep,
            essentialExpenseIndex: essentialExpenseIndex,
            completedDecisionIDs: Array(completedDecisionIDs),
            budgetPlan: budgetViewModel.plan,
            isCompleted: currentStep == .completion
        )
        progressService.saveProgress(snapshot)
    }
}

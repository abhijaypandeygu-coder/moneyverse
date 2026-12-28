import SwiftUI

/// Root container view for World 01 — SURVIVE.
public struct SurviveWorldView: View {
    @State private var viewModel: SurviveViewModel

    public init(coordinator: AppCoordinator) {
        let vm = SurviveViewModel(
            financialStateService: coordinator.financialStateService,
            onReturnToDashboard: {
                coordinator.returnToDashboard()
            }
        )
        self._viewModel = State(initialValue: vm)
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                liveStatusHeader

                if let errorMessage = viewModel.errorMessage {
                    StandardCard(borderColor: SemanticColors.negative.opacity(0.6)) {
                        HStack(alignment: .top, spacing: 10) {
                            RiskBadge("Transaction Rejected")
                            Text(errorMessage)
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textPrimary)
                        }
                    }
                }

                currentStepView
            }
            .padding(20)
            .frame(maxWidth: 820)
            .frame(maxWidth: .infinity)
        }
        .moneyverseBackground(.simulation)
        .navigationTitle("SURVIVE")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .sheet(item: Binding(
            get: { viewModel.activeConsequence },
            set: { if $0 == nil { viewModel.dismissConsequence() } }
        )) { consequence in
            ConsequenceView(consequence: consequence) {
                viewModel.dismissConsequence()
            }
        }
    }

    private var liveStatusHeader: some View {
        StandardCard(padding: 14) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Cash: \(viewModel.currentState.availableCash.formatted())")
                        .moneyverseTypography(.currencyLineItem)
                        .foregroundStyle(SemanticColors.textPrimary)

                    Spacer()

                    Text("Savings: \(viewModel.currentState.savings.formatted())")
                        .moneyverseTypography(.currencyLineItem)
                        .foregroundStyle(SemanticColors.positive)

                    Spacer()

                    Text("Stability: \(viewModel.currentStability.score)")
                        .moneyverseTypography(.currencyLineItem)
                        .foregroundStyle(SemanticColors.accent)
                }

                LinearProgressBar(
                    progress: viewModel.stepProgressFraction,
                    label: "SURVIVE step progress"
                )
            }
        }
    }

    @ViewBuilder
    private var currentStepView: some View {
        switch viewModel.currentStep {
        case .introduction:
            ScenarioIntroductionView(
                scenario: viewModel.scenario,
                initialState: viewModel.currentState,
                objectives: viewModel.objectives
            ) {
                viewModel.startScenario()
            }

        case .budgetAllocation:
            BudgetAllocationView(viewModel: viewModel.budgetViewModel) {
                viewModel.commitBudgetPlan()
            }

        case .essentialExpenses:
            if let decision = viewModel.currentEssentialDecision {
                EssentialExpensesView(
                    decision: decision,
                    stepNumber: viewModel.essentialExpenseIndex + 1,
                    totalSteps: viewModel.scenario.essentialDecisions.count,
                    selectedOptionID: $viewModel.selectedEssentialOptionID
                ) {
                    viewModel.submitEssentialDecision()
                }
            }

        case .discretionarySpending:
            DiscretionarySpendingView(viewModel: viewModel.spendingViewModel) {
                viewModel.submitDiscretionaryDecision()
            }

        case .emergencyEvent:
            EmergencyEventView(
                viewModel: viewModel.emergencyViewModel,
                currentState: viewModel.currentState
            ) {
                viewModel.submitEmergencyResolution()
            }

        case .completion:
            SurviveCompletionView(
                finalState: viewModel.currentState,
                stability: viewModel.currentStability,
                learningOutcomes: viewModel.scenario.learningOutcomes,
                onReturnToDashboard: viewModel.returnToDashboard,
                onReplayScenario: viewModel.restartSurviveScenario
            )
        }
    }
}

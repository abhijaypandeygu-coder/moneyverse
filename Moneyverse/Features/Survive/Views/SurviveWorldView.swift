import SwiftUI

/// Root container view for World 01 — SURVIVE with step strip, animated transitions, and audio cues.
public struct SurviveWorldView: View {
    @State private var viewModel: SurviveViewModel
    private let soundManager: SoundManager
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let stepLabels = ["Intro", "Budget", "Essentials", "Wants", "Event", "Summary"]

    public init(coordinator: AppCoordinator) {
        let vm = SurviveViewModel(
            financialStateService: coordinator.financialStateService,
            onReturnToDashboard: {
                coordinator.returnToDashboard()
            }
        )
        self._viewModel = State(initialValue: vm)
        self.soundManager = coordinator.dependencies.soundManager
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                liveStatusHeader

                WorldStepStrip(
                    titles: stepLabels,
                    currentIndex: viewModel.currentStep.rawValue
                )

                if let errorMessage = viewModel.errorMessage {
                    StandardCard(borderColor: SemanticColors.negative.opacity(0.6)) {
                        HStack(alignment: .top, spacing: 10) {
                            RiskBadge("Transaction Rejected")
                            Text(errorMessage)
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textPrimary)
                        }
                    }
                    .transition(AnimationPresets.cardEntrance(reduceMotion: reduceMotion))
                }

                currentStepView
                    .id(viewModel.currentStep)
                    .transition(AnimationPresets.screenTransition(reduceMotion: reduceMotion))
            }
            .padding(20)
            .frame(maxWidth: 820)
            .frame(maxWidth: .infinity)
            .animation(
                MotionManager.animation(AnimationPresets.editorialEaseOut, reduceMotion: reduceMotion),
                value: viewModel.currentStep
            )
        }
        .moneyverseBackground(.simulation)
        .navigationTitle("SURVIVE")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .onChange(of: viewModel.currentStep) { _, newStep in
            switch newStep {
            case .essentialExpenses:
                soundManager.play(.coinTransfer)
            case .completion:
                soundManager.play(.levelComplete)
            case .emergencyEvent:
                soundManager.play(.warning)
            default:
                soundManager.play(.confirm)
            }
        }
        .onChange(of: viewModel.errorMessage) { _, newError in
            if newError != nil {
                soundManager.play(.warning)
            }
        }
        .sheet(item: Binding(
            get: { viewModel.activeConsequence },
            set: { if $0 == nil { viewModel.dismissConsequence() } }
        )) { consequence in
            ConsequenceView(consequence: consequence) {
                soundManager.play(.tap)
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
                        .contentTransition(reduceMotion ? .identity : .numericText())

                    Spacer()

                    Text("Savings: \(viewModel.currentState.savings.formatted())")
                        .moneyverseTypography(.currencyLineItem)
                        .foregroundStyle(SemanticColors.positive)
                        .contentTransition(reduceMotion ? .identity : .numericText())

                    Spacer()

                    Text("Stability: \(viewModel.currentStability.score)")
                        .moneyverseTypography(.currencyLineItem)
                        .foregroundStyle(SemanticColors.accent)
                        .contentTransition(reduceMotion ? .identity : .numericText())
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
                    soundManager.play(.ripple)
                    viewModel.submitEssentialDecision()
                }
            }

        case .discretionarySpending:
            DiscretionarySpendingView(viewModel: viewModel.spendingViewModel) {
                soundManager.play(.ripple)
                viewModel.submitDiscretionaryDecision()
            }

        case .emergencyEvent:
            EmergencyEventView(
                viewModel: viewModel.emergencyViewModel,
                currentState: viewModel.currentState
            ) {
                soundManager.play(.ripple)
                viewModel.submitEmergencyResolution()
            }

        case .completion:
            SurviveCompletionView(
                finalState: viewModel.currentState,
                stability: viewModel.currentStability,
                learningOutcomes: viewModel.scenario.learningOutcomes,
                onReturnToDashboard: {
                    soundManager.play(.tap)
                    viewModel.returnToDashboard()
                },
                onReplayScenario: {
                    soundManager.play(.tap)
                    viewModel.restartSurviveScenario()
                }
            )
        }
    }
}

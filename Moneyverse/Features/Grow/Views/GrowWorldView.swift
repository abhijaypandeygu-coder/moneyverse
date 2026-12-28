import SwiftUI

/// Root container view for World 03 — GROW with interactive step pills, transitions, and audio cues.
public struct GrowWorldView: View {
    @State private var viewModel: GrowViewModel
    private let soundManager: SoundManager
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let stepLabels = ["Intro", "Savings", "Interest", "Timeline", "Inflation", "Compare", "Summary"]

    public init(coordinator: AppCoordinator) {
        let vm = GrowViewModel(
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
                WorldStepStrip(
                    titles: stepLabels,
                    currentIndex: viewModel.currentStep.rawValue
                ) { selectedIndex in
                    if let step = GrowStep(rawValue: selectedIndex) {
                        soundManager.play(.tap)
                        viewModel.goToStep(step)
                    }
                }

                LinearProgressBar(
                    progress: viewModel.progressFraction,
                    label: "GROW world progress"
                )

                currentStepView
                    .id(viewModel.currentStep)
                    .transition(AnimationPresets.screenTransition(reduceMotion: reduceMotion))
            }
            .padding(20)
            .frame(maxWidth: 860)
            .frame(maxWidth: .infinity)
            .animation(
                MotionManager.animation(AnimationPresets.editorialEaseOut, reduceMotion: reduceMotion),
                value: viewModel.currentStep
            )
        }
        .moneyverseBackground(.simulation)
        .navigationTitle("GROW")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .onChange(of: viewModel.currentStep) { _, newStep in
            if newStep == .completion {
                soundManager.play(.levelComplete)
            } else {
                soundManager.play(.confirm)
            }
        }
    }

    @ViewBuilder
    private var currentStepView: some View {
        switch viewModel.currentStep {
        case .introduction:
            GrowIntroductionView(currentState: viewModel.currentState) {
                viewModel.advanceStep()
            }

        case .savings:
            SavingsSystemView(viewModel: viewModel.savingsViewModel) {
                soundManager.play(.coinTransfer)
                viewModel.advanceStep()
            }

        case .compoundInterest:
            CompoundInterestView(viewModel: viewModel.simulationViewModel) {
                viewModel.advanceStep()
            }

        case .timeline:
            InvestmentTimelineView(viewModel: viewModel.simulationViewModel) {
                viewModel.advanceStep()
            }

        case .inflation:
            InflationSimulatorView(viewModel: viewModel.simulationViewModel) {
                viewModel.advanceStep()
            }

        case .comparison:
            ScenarioComparisonView(viewModel: viewModel.comparisonViewModel) {
                viewModel.advanceStep()
            }

        case .completion:
            GrowCompletionView(
                currentState: viewModel.currentState,
                onReturnToDashboard: {
                    soundManager.play(.tap)
                    viewModel.returnToDashboard()
                },
                onExploreLab: {
                    soundManager.play(.tap)
                    viewModel.goToStep(.compoundInterest)
                }
            )
        }
    }
}

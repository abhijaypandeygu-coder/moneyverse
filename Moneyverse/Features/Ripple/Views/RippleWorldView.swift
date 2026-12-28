import SwiftUI

/// Root container view for World 04 — RIPPLE with interactive step pills, ripple animations, and sound cues.
public struct RippleWorldView: View {
    @State private var viewModel: RippleViewModel
    private let soundManager: SoundManager
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(coordinator: AppCoordinator) {
        let vm = RippleViewModel(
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
                    titles: RippleStep.allCases.map(\.title),
                    currentIndex: viewModel.currentStep.rawValue
                ) { index in
                    if let step = RippleStep(rawValue: index) {
                        soundManager.play(.tap)
                        viewModel.goToStep(step)
                    }
                }

                if let errorMessage = viewModel.errorMessage {
                    StandardCard(borderColor: SemanticColors.negative.opacity(0.6)) {
                        HStack(spacing: 10) {
                            RiskBadge("Branch Notice")
                            Text(errorMessage)
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textPrimary)
                        }
                    }
                }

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
        .navigationTitle("RIPPLE")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .onChange(of: viewModel.currentStep) { _, newStep in
            switch newStep {
            case .visualization:
                soundManager.play(.ripple)
            case .completion:
                soundManager.play(.levelComplete)
            default:
                soundManager.play(.confirm)
            }
        }
    }

    @ViewBuilder
    private var currentStepView: some View {
        switch viewModel.currentStep {
        case .introduction:
            RippleIntroductionView(
                recordedCount: viewModel.originalTimeline.events.count,
                onExploreTimeline: { viewModel.goToStep(.timeline) },
                onRunGuidedExample: { viewModel.runGuidedExampleBranch() }
            )

        case .timeline:
            DecisionTimelineView(viewModel: viewModel) {
                viewModel.goToStep(.visualization)
            }

        case .visualization:
            RippleVisualizationView(viewModel: viewModel) {
                viewModel.goToStep(.comparison)
            }

        case .comparison:
            FutureComparisonView(comparison: viewModel.activeComparison) {
                viewModel.goToStep(.replay)
            }

        case .replay:
            ReplayView(viewModel: viewModel) {
                viewModel.goToStep(.reflection)
            }

        case .reflection:
            ReflectionView(reflection: viewModel.activeReflection) {
                viewModel.advanceStep()
            }

        case .completion:
            RippleCompletionView(
                branchCount: viewModel.branches.count,
                recordedDecisionCount: viewModel.originalTimeline.events.count,
                onExploreAgain: { viewModel.goToStep(.timeline) },
                onReturnToDashboard: {
                    soundManager.play(.tap)
                    viewModel.returnToDashboard()
                }
            )
        }
    }
}

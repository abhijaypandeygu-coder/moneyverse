import SwiftUI

/// Root container view for World 02 — DETECT with smooth step transitions and audio cues.
public struct DetectWorldView: View {
    @State private var viewModel: DetectViewModel
    private let soundManager: SoundManager
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(coordinator: AppCoordinator) {
        let vm = DetectViewModel(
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
            VStack(alignment: .leading, spacing: 20) {
                currentView
                    .transition(AnimationPresets.screenTransition(reduceMotion: reduceMotion))
            }
            .padding(20)
            .frame(maxWidth: 820)
            .frame(maxWidth: .infinity)
            .animation(
                MotionManager.animation(AnimationPresets.editorialEaseOut, reduceMotion: reduceMotion),
                value: viewModel.screenState
            )
        }
        .moneyverseBackground(.simulation)
        .navigationTitle("DETECT")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .onChange(of: viewModel.screenState) { _, newState in
            switch newState {
            case .completion:
                soundManager.play(.levelComplete)
            case .inbox, .awarenessDashboard:
                soundManager.play(.confirm)
            case .investigating:
                soundManager.play(.tap)
            case .introduction:
                break
            }
        }
    }

    @ViewBuilder
    private var currentView: some View {
        switch viewModel.screenState {
        case .introduction:
            DetectIntroductionView(totalMessages: viewModel.messages.count) {
                soundManager.play(.confirm)
                viewModel.startInbox()
            }

        case .inbox:
            DetectInboxView(
                messages: viewModel.messages,
                sessionForMessage: viewModel.session(for:),
                completedCount: viewModel.completedCount,
                awarenessScore: viewModel.overallAwarenessScore,
                onSelectMessage: { message in
                    soundManager.play(.tap)
                    viewModel.openMessage(message)
                },
                onOpenAwareness: {
                    soundManager.play(.tap)
                    viewModel.openAwarenessDashboard()
                }
            )

        case .investigating:
            if let investigationVM = viewModel.activeInvestigation {
                VStack(alignment: .leading, spacing: 16) {
                    BackNavigationButton(title: "Inbox") {
                        soundManager.play(.tap)
                        viewModel.closeInvestigation()
                    }

                    WorldStepStrip(
                        titles: ["Inspect", "Classify", "Decide", "Result"],
                        currentIndex: investigationVM.currentStep.rawValue
                    )

                    Group {
                        switch investigationVM.currentStep {
                        case .inspectMessageAndEvidence:
                            MessageDetailView(viewModel: investigationVM)
                        case .classifyScam:
                            ScamIdentificationView(viewModel: investigationVM)
                        case .chooseDecision:
                            DecisionSelectionView(
                                viewModel: investigationVM,
                                priorCompletedCount: viewModel.completedCount
                            )
                        case .resultExplanation:
                            if let result = investigationVM.result {
                                RiskExplanationView(result: result) {
                                    soundManager.play(.tap)
                                    viewModel.closeInvestigation()
                                }
                                .onAppear {
                                    soundManager.play(result.isSafeResponse ? .success : .warning)
                                }
                            }
                        }
                    }
                    .transition(AnimationPresets.screenTransition(reduceMotion: reduceMotion))
                    .animation(
                        MotionManager.animation(AnimationPresets.editorialEaseOut, reduceMotion: reduceMotion),
                        value: investigationVM.currentStep
                    )
                }
            }

        case .awarenessDashboard:
            AwarenessDashboardView(
                score: viewModel.overallAwarenessScore,
                completedCount: viewModel.completedCount,
                totalCount: viewModel.messages.count,
                onBackToInbox: {
                    soundManager.play(.tap)
                    viewModel.startInbox()
                }
            )

        case .completion:
            DetectCompletionView(
                awarenessScore: viewModel.overallAwarenessScore,
                completedCount: viewModel.completedCount,
                onReviewInbox: {
                    soundManager.play(.tap)
                    viewModel.startInbox()
                },
                onReturnToDashboard: {
                    soundManager.play(.tap)
                    viewModel.returnToDashboard()
                }
            )
        }
    }
}

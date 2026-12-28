import SwiftUI

/// Root container view for World 02 — DETECT.
public struct DetectWorldView: View {
    @State private var viewModel: DetectViewModel

    public init(coordinator: AppCoordinator) {
        let vm = DetectViewModel(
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
                currentView
            }
            .padding(20)
            .frame(maxWidth: 820)
            .frame(maxWidth: .infinity)
        }
        .moneyverseBackground(.simulation)
        .navigationTitle("DETECT")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    @ViewBuilder
    private var currentView: some View {
        switch viewModel.screenState {
        case .introduction:
            DetectIntroductionView(totalMessages: viewModel.messages.count) {
                viewModel.startInbox()
            }

        case .inbox:
            DetectInboxView(
                messages: viewModel.messages,
                sessionForMessage: viewModel.session(for:),
                completedCount: viewModel.completedCount,
                awarenessScore: viewModel.overallAwarenessScore,
                onSelectMessage: viewModel.openMessage,
                onOpenAwareness: viewModel.openAwarenessDashboard
            )

        case .investigating:
            if let investigationVM = viewModel.activeInvestigation {
                VStack(alignment: .leading, spacing: 16) {
                    BackNavigationButton(title: "Inbox") {
                        viewModel.closeInvestigation()
                    }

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
                                viewModel.closeInvestigation()
                            }
                        }
                    }
                }
            }

        case .awarenessDashboard:
            AwarenessDashboardView(
                score: viewModel.overallAwarenessScore,
                completedCount: viewModel.completedCount,
                totalCount: viewModel.messages.count,
                onBackToInbox: viewModel.startInbox
            )

        case .completion:
            DetectCompletionView(
                awarenessScore: viewModel.overallAwarenessScore,
                completedCount: viewModel.completedCount,
                onReviewInbox: viewModel.startInbox,
                onReturnToDashboard: viewModel.returnToDashboard
            )
        }
    }
}

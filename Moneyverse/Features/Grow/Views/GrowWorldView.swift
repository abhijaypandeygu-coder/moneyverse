import SwiftUI

/// Root container view for World 03 — GROW.
public struct GrowWorldView: View {
    @State private var viewModel: GrowViewModel

    public init(coordinator: AppCoordinator) {
        let vm = GrowViewModel(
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
                LinearProgressBar(
                    progress: viewModel.progressFraction,
                    label: "GROW world progress"
                )

                currentStepView
            }
            .padding(20)
            .frame(maxWidth: 860)
            .frame(maxWidth: .infinity)
        }
        .moneyverseBackground(.simulation)
        .navigationTitle("GROW")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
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
                onReturnToDashboard: viewModel.returnToDashboard,
                onExploreLab: {
                    viewModel.goToStep(.compoundInterest)
                }
            )
        }
    }
}

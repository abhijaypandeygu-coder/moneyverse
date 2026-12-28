import SwiftUI

/// Response selection screen executing the user's choice through Module 4 `DecisionEngine`.
public struct DecisionSelectionView: View {
    @Bindable var viewModel: InvestigationViewModel
    private let priorCompletedCount: Int

    public init(viewModel: InvestigationViewModel, priorCompletedCount: Int) {
        self.viewModel = viewModel
        self.priorCompletedCount = priorCompletedCount
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Choose Your Response", eyebrow: "Safe Decision-Making")

            if let errorMessage = viewModel.errorMessage {
                StandardCard(borderColor: SemanticColors.negative.opacity(0.6)) {
                    HStack(spacing: 10) {
                        RiskBadge("Action Notice")
                        Text(errorMessage)
                            .moneyverseTypography(.bodySecondary)
                            .foregroundStyle(SemanticColors.textPrimary)
                    }
                }
            }

            ForEach(DetectResponseType.allCases) { response in
                DecisionCard(
                    title: response.rawValue,
                    description: response.description,
                    impactText: response.isSafeAction ? "Safe" : "Hypothetical Risk",
                    impactDirection: response.isSafeAction ? .positive : .negative,
                    isSelected: viewModel.session.selectedResponse == response
                ) {
                    viewModel.selectResponse(response)
                }
            }

            PrimaryButton(
                "Submit Investigation",
                systemImage: "checkmark.shield.fill",
                isEnabled: viewModel.session.selectedResponse != nil
            ) {
                viewModel.submitInvestigation(priorCompletedCount: priorCompletedCount)
            }
        }
    }
}

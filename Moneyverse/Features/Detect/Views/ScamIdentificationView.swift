import SwiftUI

/// Multi-select scam classification view grounded in collected evidence.
public struct ScamIdentificationView: View {
    @Bindable var viewModel: InvestigationViewModel

    public init(viewModel: InvestigationViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Classify This Message", eyebrow: "Select One or More Patterns")

            InformationCard(
                title: "Evidence Collected: \(viewModel.collectedCount)",
                message: "Select all scam patterns supported by the evidence, or choose 'Appears Legitimate' / 'Suspicious (Insufficient Evidence)' when appropriate."
            )

            ForEach(ScamCategory.allCases) { category in
                let isSelected = viewModel.session.selectedCategories.contains(category)
                DecisionCard(
                    title: category.rawValue,
                    description: category.summary,
                    isSelected: isSelected
                ) {
                    viewModel.toggleCategory(category)
                }
            }

            PrimaryButton(
                "Choose Your Response",
                systemImage: "arrow.right",
                isEnabled: !viewModel.session.selectedCategories.isEmpty
            ) {
                viewModel.advanceToDecision()
            }
        }
    }
}

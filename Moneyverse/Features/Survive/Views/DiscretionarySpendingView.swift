import SwiftUI

/// Step 4: Needs-vs-wants discretionary spending decision with explicit Opportunity Cost panel.
public struct DiscretionarySpendingView: View {
    @Bindable var viewModel: SpendingDecisionViewModel
    private let onSubmit: () -> Void

    public init(
        viewModel: SpendingDecisionViewModel,
        onSubmit: @escaping () -> Void
    ) {
        self.viewModel = viewModel
        self.onSubmit = onSubmit
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(viewModel.decision.title, eyebrow: "Needs vs Wants")

            InformationCard(
                title: "Discretionary Choice",
                message: viewModel.decision.scenarioDescription,
                badgeText: "Optional Want"
            )

            InsightCard(
                category: "Opportunity Cost",
                title: "What else \(viewModel.opportunityCost.purchaseAmount.formatted()) can do",
                explanation: "\(viewModel.opportunityCost.emergencyReserveImpact) \(viewModel.opportunityCost.debtImpactNote)",
                sentiment: .neutral
            )

            ForEach(viewModel.decision.options) { option in
                DecisionCard(
                    title: option.title,
                    description: option.description,
                    impactText: formattedImpact(for: option),
                    impactDirection: impactDirection(for: option),
                    isSelected: viewModel.selectedOptionID == option.optionID
                ) {
                    viewModel.selectedOptionID = option.optionID
                }
            }

            PrimaryButton(
                "Lock In Decision",
                systemImage: "arrow.right",
                isEnabled: viewModel.selectedOptionID != nil,
                action: onSubmit
            )
        }
    }

    private func formattedImpact(for option: DecisionOption) -> String {
        for effect in option.effects {
            if case .recordExpense(let amount) = effect, amount.isPositive {
                return "-\(amount.formatted())"
            }
        }
        return "₹0 spent"
    }

    private func impactDirection(for option: DecisionOption) -> FinancialIndicator.Direction {
        for effect in option.effects {
            if case .recordExpense(let amount) = effect, amount.isPositive {
                return .negative
            }
        }
        return .positive
    }
}

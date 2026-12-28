import SwiftUI

/// Step 5: Unexpected financial event resolution with emergency reserve & shortfall visibility.
public struct EmergencyEventView: View {
    @Bindable var viewModel: EmergencyEventViewModel
    private let currentState: FinancialState
    private let onResolve: () -> Void

    public init(
        viewModel: EmergencyEventViewModel,
        currentState: FinancialState,
        onResolve: @escaping () -> Void
    ) {
        self.viewModel = viewModel
        self.currentState = currentState
        self.onResolve = onResolve
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(viewModel.emergencyEvent.event.title, eyebrow: "Unexpected Event")

            ElevatedCard {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        RiskBadge(viewModel.emergencyEvent.severity.rawValue)
                        Spacer()
                        Text(viewModel.emergencyEvent.expenseAmount.formatted())
                            .moneyverseTypography(.currencyBalance)
                            .foregroundStyle(SemanticColors.negative)
                    }

                    Text(viewModel.emergencyEvent.event.description)
                        .moneyverseTypography(.bodyPrimary)
                        .foregroundStyle(SemanticColors.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)

                    Divider().overlay(SemanticColors.divider)

                    AccessibleFinancialRow(
                        title: "Available Cash",
                        value: currentState.availableCash.formatted(),
                        sentiment: viewModel.canCoverWithCash(currentState) ? .positive : .negative
                    )

                    AccessibleFinancialRow(
                        title: "Emergency Savings",
                        value: currentState.savings.formatted(),
                        sentiment: viewModel.canCoverWithSavings(currentState) ? .positive : .neutral
                    )
                }
            }

            if let shortfall = viewModel.shortfall(for: currentState) {
                InsightCard(
                    category: "Insufficient Funds Notice",
                    title: "Shortfall of \(shortfall.formatted())",
                    explanation: "Combined cash and savings (\( (currentState.availableCash + currentState.savings).formatted() )) are below the \(viewModel.emergencyEvent.expenseAmount.formatted()) expense. Borrowing is available to resolve the shortfall without negative balances.",
                    sentiment: .risk
                )
            }

            ForEach(viewModel.emergencyEvent.event.resolutionOptions) { option in
                DecisionCard(
                    title: option.title,
                    description: option.description,
                    impactText: impactLabel(for: option),
                    impactDirection: .negative,
                    isSelected: viewModel.selectedOptionID == option.optionID
                ) {
                    viewModel.selectedOptionID = option.optionID
                }
            }

            PrimaryButton(
                "Resolve Emergency",
                systemImage: "checkmark.shield.fill",
                isEnabled: viewModel.selectedOptionID != nil,
                action: onResolve
            )
        }
    }

    private func impactLabel(for option: DecisionOption) -> String? {
        for effect in option.effects {
            switch effect {
            case .decreaseSavings(let amount), .recordExpense(let amount), .increaseDebt(let amount):
                return amount.formatted()
            default:
                continue
            }
        }
        return nil
    }
}

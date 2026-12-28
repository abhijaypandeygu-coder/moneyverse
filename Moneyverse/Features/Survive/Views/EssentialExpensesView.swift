import SwiftUI

/// Step 3: Sequential essential expense decisions (Housing, Food, Transport & Utilities).
public struct EssentialExpensesView: View {
    private let decision: FinancialDecision
    private let stepNumber: Int
    private let totalSteps: Int
    @Binding private var selectedOptionID: String?
    private let onSubmit: () -> Void

    public init(
        decision: FinancialDecision,
        stepNumber: Int,
        totalSteps: Int,
        selectedOptionID: Binding<String?>,
        onSubmit: @escaping () -> Void
    ) {
        self.decision = decision
        self.stepNumber = stepNumber
        self.totalSteps = totalSteps
        self._selectedOptionID = selectedOptionID
        self.onSubmit = onSubmit
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(
                decision.title,
                eyebrow: "Essential Expense \(stepNumber) of \(totalSteps)"
            )

            InformationCard(
                title: decision.characterOrEvent ?? "Essential Obligation",
                message: decision.scenarioDescription,
                badgeText: "Essential"
            )

            ForEach(decision.options) { option in
                DecisionCard(
                    title: option.title,
                    description: option.description,
                    impactText: formattedEffect(for: option),
                    impactDirection: .negative,
                    isSelected: selectedOptionID == option.optionID
                ) {
                    selectedOptionID = option.optionID
                }
            }

            PrimaryButton(
                "Confirm Expense Choice",
                systemImage: "arrow.right",
                isEnabled: selectedOptionID != nil,
                action: onSubmit
            )
        }
    }

    private func formattedEffect(for option: DecisionOption) -> String? {
        for effect in option.effects {
            if case .recordExpense(let amount) = effect {
                return "-\(amount.formatted())"
            }
        }
        return nil
    }
}

import SwiftUI

/// Step 2: Interactive budget planning across 6 categories with real-time remaining balance.
public struct BudgetAllocationView: View {
    @Bindable var viewModel: BudgetAllocationViewModel
    private let onConfirmBudget: () -> Void

    public init(
        viewModel: BudgetAllocationViewModel,
        onConfirmBudget: @escaping () -> Void
    ) {
        self.viewModel = viewModel
        self.onConfirmBudget = onConfirmBudget
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Allocate Your Budget", eyebrow: "Planning Step")

            budgetOverviewCard

            if let validationError = viewModel.validationErrorMessage {
                StandardCard(borderColor: SemanticColors.negative.opacity(0.6)) {
                    HStack(spacing: 10) {
                        RiskBadge("Budget Limit")
                        Text(validationError)
                            .moneyverseTypography(.bodySecondary)
                            .foregroundStyle(SemanticColors.textPrimary)
                    }
                }
            }

            ForEach(viewModel.plan.allocations) { allocation in
                categoryCard(for: allocation)
            }

            PrimaryButton(
                "Confirm Budget Plan",
                systemImage: "checkmark.circle.fill",
                action: onConfirmBudget
            )
        }
    }

    private var budgetOverviewCard: some View {
        ElevatedCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Remaining Unallocated")
                            .moneyverseTypography(.metadataLabel)
                            .foregroundStyle(SemanticColors.textSecondary)
                        Text(viewModel.plan.remainingUnallocated.formatted())
                            .moneyverseTypography(.currencyBalance)
                            .foregroundStyle(
                                viewModel.plan.remainingUnallocated.isZero
                                ? SemanticColors.positive
                                : SemanticColors.textPrimary
                            )
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Allocated")
                            .moneyverseTypography(.metadataLabel)
                            .foregroundStyle(SemanticColors.textSecondary)
                        Text("\(viewModel.plan.totalAllocated.formatted()) / \(viewModel.plan.totalBudget.formatted())")
                            .moneyverseTypography(.currencyLineItem)
                            .foregroundStyle(SemanticColors.textPrimary)
                    }
                }

                LinearProgressBar(
                    progress: viewModel.plan.utilizationRatio,
                    label: "Budget utilization"
                )
            }
        }
    }

    private func categoryCard(for allocation: BudgetAllocation) -> some View {
        let category = allocation.category
        return StandardCard(padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    CategoryLabel(category.title, systemImage: category.systemImage)
                    Spacer()
                    Text(allocation.allocatedAmount.formatted())
                        .moneyverseTypography(.currencyLineItem)
                        .foregroundStyle(SemanticColors.textPrimary)
                }

                Text(category.description)
                    .moneyverseTypography(.caption)
                    .foregroundStyle(SemanticColors.textSecondary)

                HStack(spacing: 12) {
                    IconButton(
                        systemImage: "minus",
                        accessibilityLabel: "Decrease \(category.title) by ₹500"
                    ) {
                        viewModel.adjustAllocation(for: category, deltaRupees: -500)
                    }

                    Slider(
                        value: Binding(
                            get: { Double(allocation.allocatedAmount.minorUnits / 100) },
                            set: { viewModel.updateAllocation(for: category, rupees: Int64(($0 / 100).rounded() * 100)) }
                        ),
                        in: 0...Double(viewModel.plan.totalBudget.minorUnits / 100),
                        step: 100
                    )
                    .tint(SemanticColors.accent)
                    .accessibilityLabel("\(category.title) allocation")
                    .accessibilityValue(allocation.allocatedAmount.formatted())

                    IconButton(
                        systemImage: "plus",
                        accessibilityLabel: "Increase \(category.title) by ₹500"
                    ) {
                        viewModel.adjustAllocation(for: category, deltaRupees: 500)
                    }
                }

                HStack {
                    Text("Recommended: \(category.recommendedAmount.formatted())")
                        .moneyverseTypography(.caption)
                        .foregroundStyle(SemanticColors.textTertiary)
                    Spacer()
                    StatusBadge(
                        allocation.status.rawValue,
                        tone: allocation.status == .belowMinimum ? .warning : .neutral
                    )
                }
            }
        }
    }
}

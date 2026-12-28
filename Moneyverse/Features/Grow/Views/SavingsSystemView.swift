import SwiftUI

/// Interactive savings allocation & strategy comparison view wired to Module 4.
public struct SavingsSystemView: View {
    @Bindable var viewModel: SavingsViewModel
    private let onContinue: () -> Void

    public init(viewModel: SavingsViewModel, onContinue: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onContinue = onContinue
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Allocate to Savings", eyebrow: "Module 4 Transfer")

            ElevatedCard {
                VStack(alignment: .leading, spacing: 12) {
                    AccessibleFinancialRow(
                        title: "Available Cash",
                        value: viewModel.currentState.availableCash.formatted()
                    )
                    AccessibleFinancialRow(
                        title: "Current Savings",
                        value: viewModel.currentState.savings.formatted(),
                        sentiment: viewModel.currentState.savings.isPositive ? .positive : .neutral
                    )
                    AccessibleFinancialRow(
                        title: "Total Assets (Preserved)",
                        value: viewModel.currentState.totalAssets.formatted()
                    )
                }
            }

            if let errorMessage = viewModel.errorMessage {
                StandardCard(borderColor: SemanticColors.negative.opacity(0.6)) {
                    HStack(spacing: 10) {
                        RiskBadge("Transfer Rejected")
                        Text(errorMessage)
                            .moneyverseTypography(.bodySecondary)
                            .foregroundStyle(SemanticColors.textPrimary)
                    }
                }
            }

            if let confirmation = viewModel.confirmationMessage {
                InsightCard(
                    category: "Savings Confirmed",
                    title: "Net Worth Preserved",
                    explanation: confirmation,
                    sentiment: .positive
                )
            }

            StandardCard {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Amount to Save")
                            .moneyverseTypography(.cardTitle)
                            .foregroundStyle(SemanticColors.textPrimary)
                        Spacer()
                        Text(Money(rupees: viewModel.selectedAmountRupees).formatted())
                            .moneyverseTypography(.currencyBalance)
                            .foregroundStyle(SemanticColors.accent)
                    }

                    if viewModel.maxAllocatableRupees > 0 {
                        Slider(
                            value: Binding(
                                get: { Double(viewModel.selectedAmountRupees) },
                                set: { viewModel.selectedAmountRupees = Int64(($0 / 100).rounded() * 100) }
                            ),
                            in: 0...Double(viewModel.maxAllocatableRupees),
                            step: 100
                        )
                        .tint(SemanticColors.accent)
                        .accessibilityLabel("Amount to transfer to savings")
                        .accessibilityValue(Money(rupees: viewModel.selectedAmountRupees).formatted())
                    } else {
                        Text("No available cash left to transfer.")
                            .moneyverseTypography(.bodySecondary)
                            .foregroundStyle(SemanticColors.textSecondary)
                    }

                    SecondaryButton(
                        "Confirm Transfer to Savings",
                        systemImage: "arrow.down.circle.fill",
                        isEnabled: viewModel.selectedAmountRupees > 0 && viewModel.maxAllocatableRupees >= viewModel.selectedAmountRupees
                    ) {
                        viewModel.confirmAllocation()
                    }
                }
            }

            SectionHeader("Compare Saving Choices", eyebrow: "Habit Trade-offs")

            ForEach(GrowthPresets.savingStrategies) { strategy in
                StandardCard(padding: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(strategy.title)
                                .moneyverseTypography(.cardTitle)
                                .foregroundStyle(SemanticColors.textPrimary)
                            Spacer()
                            Text(strategy.amount.formatted())
                                .moneyverseTypography(.currencyLineItem)
                                .foregroundStyle(SemanticColors.accent)
                        }
                        Text(strategy.stabilityNote)
                            .moneyverseTypography(.bodySecondary)
                            .foregroundStyle(SemanticColors.textSecondary)
                    }
                }
            }

            if !viewModel.allocationHistory.isEmpty {
                SectionHeader("Savings History")
                ForEach(viewModel.allocationHistory) { record in
                    StandardCard(padding: 12) {
                        AccessibleFinancialRow(
                            title: "Saved",
                            value: "+\(record.amount.formatted()) (Total: \(record.resultingSavings.formatted()))",
                            sentiment: .positive
                        )
                    }
                }
            }

            PrimaryButton("Explore Compound Interest", systemImage: "arrow.right", action: onContinue)
        }
    }
}

import SwiftUI

/// Interactive inflation and purchasing-power simulator teaching nominal vs real returns.
public struct InflationSimulatorView: View {
    @Bindable var viewModel: GrowthSimulationViewModel
    private let onContinue: () -> Void

    public init(viewModel: GrowthSimulationViewModel, onContinue: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onContinue = onContinue
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Inflation & Purchasing Power", eyebrow: "Nominal vs Real Value")

            ElevatedCard {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Illustrative Annual Inflation Rate")
                        .moneyverseTypography(.bodySecondary)
                        .foregroundStyle(SemanticColors.textSecondary)

                    Picker("Inflation Rate", selection: $viewModel.inflationConfig.annualInflationPercent) {
                        ForEach(GrowthPresets.inflationRates, id: \.self) { rate in
                            Text("\(NSDecimalNumber(decimal: rate).intValue)%").tag(rate)
                        }
                    }
                    .pickerStyle(.segmented)

                    HStack {
                        Text("Years")
                            .moneyverseTypography(.bodySecondary)
                            .foregroundStyle(SemanticColors.textSecondary)
                        Spacer()
                        Text("\(viewModel.inflationConfig.years) years")
                            .moneyverseTypography(.currencyLineItem)
                            .foregroundStyle(SemanticColors.textPrimary)
                    }

                    Slider(
                        value: Binding(
                            get: { Double(viewModel.inflationConfig.years) },
                            set: { viewModel.inflationConfig.years = Int($0.rounded()) }
                        ),
                        in: 1...25,
                        step: 1
                    )
                    .tint(SemanticColors.accent)
                }
            }

            StandardCard {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader("Impact on \(viewModel.inflationResult.presentAmount.formatted())", eyebrow: "Simulation Assumptions")

                    AccessibleFinancialRow(
                        title: "Future Cost of Today's Basket",
                        value: viewModel.inflationResult.futureBasketCost.formatted(),
                        sentiment: .negative
                    )
                    AccessibleFinancialRow(
                        title: "Today's Purchasing Power of Future ₹10,000",
                        value: viewModel.inflationResult.purchasingPowerInTodayMoney.formatted(),
                        sentiment: .negative
                    )
                    Divider().overlay(SemanticColors.divider)
                    AccessibleFinancialRow(
                        title: "Grown at \(NSDecimalNumber(decimal: viewModel.inflationConfig.nominalReturnPercent).intValue)% (Nominal)",
                        value: viewModel.inflationResult.nominalGrownAmount.formatted()
                    )
                    AccessibleFinancialRow(
                        title: "Real Purchasing Power After Inflation",
                        value: viewModel.inflationResult.realGrownAmount.formatted(),
                        sentiment: viewModel.inflationResult.losesPurchasingPower ? .negative : .positive
                    )
                }
            }

            if viewModel.inflationResult.losesPurchasingPower {
                InsightCard(
                    category: "Key Insight",
                    title: "Positive nominal returns can still lose purchasing power",
                    explanation: "When nominal growth (\(NSDecimalNumber(decimal: viewModel.inflationConfig.nominalReturnPercent).intValue)%) is lower than inflation (\(NSDecimalNumber(decimal: viewModel.inflationConfig.annualInflationPercent).intValue)%), real purchasing power shrinks over time.",
                    sentiment: .risk
                )
            }

            PrimaryButton("Compare Two Scenarios", systemImage: "arrow.right", action: onContinue)
        }
    }
}

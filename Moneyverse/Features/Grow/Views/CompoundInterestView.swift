import SwiftUI

/// Interactive Simple vs Compound interest laboratory with configurable frequency.
public struct CompoundInterestView: View {
    @Bindable var viewModel: GrowthSimulationViewModel
    private let onContinue: () -> Void

    public init(viewModel: GrowthSimulationViewModel, onContinue: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onContinue = onContinue
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Simple vs Compound Interest", eyebrow: "Illustrative Simulation")

            ElevatedCard {
                VStack(alignment: .leading, spacing: 14) {
                    parameterRow(
                        title: "Principal",
                        value: viewModel.interestConfig.principal.formatted()
                    )
                    Slider(
                        value: Binding(
                            get: { Double(viewModel.interestConfig.principal.minorUnits / 100) },
                            set: { viewModel.interestConfig.principal = Money(rupees: Int64(($0 / 500).rounded() * 500)) }
                        ),
                        in: 1_000...50_000,
                        step: 500
                    )
                    .tint(SemanticColors.accent)

                    parameterRow(
                        title: "Annual Rate (Nominal)",
                        value: "\(NSDecimalNumber(decimal: viewModel.interestConfig.annualRatePercent).intValue)%"
                    )
                    Slider(
                        value: Binding(
                            get: { NSDecimalNumber(decimal: viewModel.interestConfig.annualRatePercent).doubleValue },
                            set: { viewModel.interestConfig.annualRatePercent = Decimal(Int($0.rounded())) }
                        ),
                        in: 0...15,
                        step: 1
                    )
                    .tint(SemanticColors.accent)

                    parameterRow(
                        title: "Duration",
                        value: "\(viewModel.interestConfig.years) years"
                    )
                    Slider(
                        value: Binding(
                            get: { Double(viewModel.interestConfig.years) },
                            set: { viewModel.interestConfig.years = Int($0.rounded()) }
                        ),
                        in: 1...30,
                        step: 1
                    )
                    .tint(SemanticColors.accent)

                    Picker("Compounding Frequency", selection: $viewModel.interestConfig.compoundingFrequency) {
                        ForEach(CompoundingFrequency.allCases) { freq in
                            Text(freq.rawValue).tag(freq)
                        }
                    }
                    .pickerStyle(.menu)
                }
            }

            StandardCard {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader("Comparison Outcome", eyebrow: "Illustrative — Not Guaranteed")

                    AccessibleFinancialRow(
                        title: "Simple Interest Final",
                        value: viewModel.interestResult.simpleFinalBalance.formatted()
                    )
                    AccessibleFinancialRow(
                        title: "Compound Interest Final",
                        value: viewModel.interestResult.compoundFinalBalance.formatted(),
                        sentiment: .positive
                    )
                    Divider().overlay(SemanticColors.divider)
                    AccessibleFinancialRow(
                        title: "Extra Compounding Growth",
                        value: "+\(viewModel.interestResult.differenceInBalance.formatted())",
                        sentiment: viewModel.interestResult.differenceInBalance.isPositive ? .positive : .neutral
                    )
                }
            }

            PrimaryButton("Explore Investment Timeline", systemImage: "arrow.right", action: onContinue)
        }
    }

    private func parameterRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .moneyverseTypography(.bodySecondary)
                .foregroundStyle(SemanticColors.textSecondary)
            Spacer()
            Text(value)
                .moneyverseTypography(.currencyLineItem)
                .foregroundStyle(SemanticColors.textPrimary)
        }
    }
}

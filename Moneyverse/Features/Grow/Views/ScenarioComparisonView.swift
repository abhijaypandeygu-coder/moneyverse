import Charts
import SwiftUI

/// Side-by-side Scenario A vs Scenario B comparison with Swift Charts and comparison table.
public struct ScenarioComparisonView: View {
    @Bindable var viewModel: ScenarioComparisonViewModel
    private let onComplete: () -> Void

    public init(viewModel: ScenarioComparisonViewModel, onComplete: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onComplete = onComplete
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Compare Strategies", eyebrow: "Scenario A vs Scenario B")

            ElevatedCard {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Adjust Scenario B Monthly Contribution")
                        .moneyverseTypography(.cardTitle)
                        .foregroundStyle(SemanticColors.textPrimary)

                    HStack {
                        Text("Scenario B Monthly")
                            .moneyverseTypography(.bodySecondary)
                            .foregroundStyle(SemanticColors.textSecondary)
                        Spacer()
                        Text(viewModel.scenarioB.configuration.periodicContribution.formatted())
                            .moneyverseTypography(.currencyLineItem)
                            .foregroundStyle(SemanticColors.accent)
                    }

                    Slider(
                        value: Binding(
                            get: { Double(viewModel.scenarioB.configuration.periodicContribution.minorUnits / 100) },
                            set: {
                                viewModel.scenarioB.configuration.periodicContribution = Money(
                                    rupees: Int64(($0 / 500).rounded() * 500)
                                )
                            }
                        ),
                        in: 500...10_000,
                        step: 500
                    )
                    .tint(SemanticColors.accent)

                    HStack {
                        Text("Scenario B Duration")
                            .moneyverseTypography(.bodySecondary)
                            .foregroundStyle(SemanticColors.textSecondary)
                        Spacer()
                        Text("\(viewModel.scenarioB.configuration.years) years")
                            .moneyverseTypography(.currencyLineItem)
                            .foregroundStyle(SemanticColors.textPrimary)
                    }

                    Slider(
                        value: Binding(
                            get: { Double(viewModel.scenarioB.configuration.years) },
                            set: { viewModel.scenarioB.configuration.years = Int($0.rounded()) }
                        ),
                        in: 1...30,
                        step: 1
                    )
                    .tint(SemanticColors.accent)
                }
            }

            ElevatedCard {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader("Growth Comparison", eyebrow: "Illustrative — Not Guaranteed")

                    Chart {
                        ForEach(viewModel.comparison.projectionA.dataPoints) { point in
                            LineMark(
                                x: .value("Year", point.year),
                                y: .value("Balance", Double(point.nominalBalance.minorUnits) / 100.0),
                                series: .value("Scenario", viewModel.scenarioA.name)
                            )
                            .foregroundStyle(BrandColors.secondaryGold)
                            .lineStyle(StrokeStyle(lineWidth: 2, dash: [4, 4]))
                        }
                        ForEach(viewModel.comparison.projectionB.dataPoints) { point in
                            LineMark(
                                x: .value("Year", point.year),
                                y: .value("Balance", Double(point.nominalBalance.minorUnits) / 100.0),
                                series: .value("Scenario", viewModel.scenarioB.name)
                            )
                            .foregroundStyle(BrandColors.positiveGreen)
                            .lineStyle(StrokeStyle(lineWidth: 2.5))
                        }
                    }
                    .frame(height: 200)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Scenario A versus Scenario B comparison chart")
                    .accessibilityValue("Scenario A final nominal \(viewModel.comparison.projectionA.finalNominalBalance.formatted()), Scenario B final nominal \(viewModel.comparison.projectionB.finalNominalBalance.formatted()).")
                }
            }

            StandardCard {
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader("Comparison Table")

                    comparisonRow(
                        metric: "Total Contributions",
                        a: viewModel.comparison.projectionA.totalContributions.formatted(),
                        b: viewModel.comparison.projectionB.totalContributions.formatted()
                    )
                    comparisonRow(
                        metric: "Growth Earned",
                        a: viewModel.comparison.projectionA.totalGrowthEarned.formatted(),
                        b: viewModel.comparison.projectionB.totalGrowthEarned.formatted()
                    )
                    comparisonRow(
                        metric: "Final Nominal",
                        a: viewModel.comparison.projectionA.finalNominalBalance.formatted(),
                        b: viewModel.comparison.projectionB.finalNominalBalance.formatted()
                    )
                    comparisonRow(
                        metric: "Real (Inflation-Adj.)",
                        a: viewModel.comparison.projectionA.finalRealBalance.formatted(),
                        b: viewModel.comparison.projectionB.finalRealBalance.formatted()
                    )

                    if !viewModel.comparison.differingParameters.isEmpty {
                        Text("Differing assumptions: \(viewModel.comparison.differingParameters.joined(separator: ", "))")
                            .moneyverseTypography(.caption)
                            .foregroundStyle(SemanticColors.textSecondary)
                    }
                }
            }

            PrimaryButton("Complete GROW World", systemImage: "checkmark.circle.fill", action: onComplete)
        }
    }

    private func comparisonRow(metric: String, a: String, b: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(metric)
                .moneyverseTypography(.caption)
                .foregroundStyle(SemanticColors.textSecondary)
            HStack {
                Text("A: \(a)")
                    .moneyverseTypography(.currencyLineItem)
                    .foregroundStyle(SemanticColors.textPrimary)
                Spacer()
                Text("B: \(b)")
                    .moneyverseTypography(.currencyLineItem)
                    .foregroundStyle(SemanticColors.positive)
            }
            Divider().overlay(SemanticColors.divider)
        }
    }
}

import SwiftUI

/// Interactive time-horizon and periodic contribution simulator paired with Swift Charts.
public struct InvestmentTimelineView: View {
    @Bindable var viewModel: GrowthSimulationViewModel
    private let onContinue: () -> Void

    public init(viewModel: GrowthSimulationViewModel, onContinue: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onContinue = onContinue
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Investment Timeline", eyebrow: "Time & Periodic Contributions")

            ElevatedCard {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("Periodic Contribution")
                            .moneyverseTypography(.bodySecondary)
                            .foregroundStyle(SemanticColors.textSecondary)
                        Spacer()
                        Text(viewModel.timelineConfig.periodicContribution.formatted())
                            .moneyverseTypography(.currencyLineItem)
                            .foregroundStyle(SemanticColors.textPrimary)
                    }

                    Slider(
                        value: Binding(
                            get: { Double(viewModel.timelineConfig.periodicContribution.minorUnits / 100) },
                            set: { viewModel.timelineConfig.periodicContribution = Money(rupees: Int64(($0 / 250).rounded() * 250)) }
                        ),
                        in: 0...10_000,
                        step: 250
                    )
                    .tint(SemanticColors.accent)

                    Picker("Contribution Frequency", selection: $viewModel.timelineConfig.contributionFrequency) {
                        ForEach(ContributionFrequency.allCases) { freq in
                            Text(freq.rawValue).tag(freq)
                        }
                    }
                    .pickerStyle(.segmented)

                    Picker("Contribution Timing", selection: $viewModel.timelineConfig.contributionTiming) {
                        ForEach(ContributionTiming.allCases) { timing in
                            Text(timing.rawValue).tag(timing)
                        }
                    }
                    .pickerStyle(.segmented)

                    Picker("Time Horizon", selection: $viewModel.timelineConfig.years) {
                        ForEach(GrowthPresets.timeHorizons, id: \.self) { yr in
                            Text("\(yr)y").tag(yr)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }

            GrowthVisualizationView(projection: viewModel.timelineProjection)

            InformationCard(
                title: "Scenario Assumptions",
                message: viewModel.timelineProjection.assumptionsSummary,
                badgeText: "Illustrative"
            )

            PrimaryButton("Explore Inflation Impact", systemImage: "arrow.right", action: onContinue)
        }
    }
}

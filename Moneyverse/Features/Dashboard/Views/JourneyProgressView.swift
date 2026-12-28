import SwiftUI

/// Displays overall journey completion, scenario counts, and decision progress.
public struct JourneyProgressView: View {
    private let progress: JourneyProgress

    public init(progress: JourneyProgress) {
        self.progress = progress
    }

    public var body: some View {
        StandardCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    CategoryLabel("Journey Progress", systemImage: "map.fill")
                    Spacer()
                    Text("\(Int((progress.overallProgress * 100).rounded()))%")
                        .moneyverseTypography(.percentage)
                        .foregroundStyle(SemanticColors.textPrimary)
                }

                LinearProgressBar(
                    progress: progress.overallProgress,
                    label: "Overall MONEYVERSE Journey"
                )

                HStack(spacing: 16) {
                    metricPill(
                        title: "Scenarios",
                        value: "\(progress.scenarioProgress.scenariosCompleted)/\(progress.scenarioProgress.availableScenarios)"
                    )
                    metricPill(
                        title: "Decisions",
                        value: "\(progress.scenarioProgress.decisionsMade)"
                    )
                    metricPill(
                        title: "Milestones",
                        value: "\(progress.completedMilestonesCount)/\(progress.totalMilestonesCount)"
                    )
                }
            }
        }
    }

    private func metricPill(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .moneyverseTypography(.caption)
                .foregroundStyle(SemanticColors.textSecondary)
            Text(value)
                .moneyverseTypography(.currencyLineItem)
                .foregroundStyle(SemanticColors.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

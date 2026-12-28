import SwiftUI

/// Distinctive world navigation card displaying theme, progress, status, and navigation CTA.
public struct WorldProgressCard: View {
    private let progress: WorldProgress
    private let action: () -> Void

    public init(progress: WorldProgress, action: @escaping () -> Void) {
        self.progress = progress
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            ElevatedCard(padding: 18) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .center) {
                        Image(systemName: progress.world.systemImage)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(SemanticColors.accent)
                            .accessibilityHidden(true)

                        Spacer()

                        statusBadge
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(progress.world.themeTitle)
                            .moneyverseTypography(.metadataLabel)
                            .foregroundStyle(SemanticColors.accent)

                        Text(progress.world.title)
                            .moneyverseTypography(.worldTitle)
                            .foregroundStyle(SemanticColors.textPrimary)
                    }

                    Text(progress.world.description)
                        .moneyverseTypography(.bodySecondary)
                        .foregroundStyle(SemanticColors.textSecondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    WorldProgressIndicator(
                        worldTitle: "Scenarios",
                        completedSteps: progress.completedScenarios,
                        totalSteps: progress.totalScenarios
                    )
                }
            }
        }
        .buttonStyle(PressFeedbackButtonStyle())
        .accessibleCardElement(
            label: "\(progress.world.title), \(progress.world.themeTitle)",
            value: "\(progress.status.rawValue), \(progress.completedScenarios) of \(progress.totalScenarios) scenarios",
            hint: "Opens \(progress.world.title).",
            isButton: true
        )
    }

    @ViewBuilder
    private var statusBadge: some View {
        switch progress.status {
        case .notStarted:
            StatusBadge(progress.status.rawValue, tone: .neutral)
        case .inProgress:
            StatusBadge(progress.status.rawValue, tone: .warning)
        case .completed:
            SuccessBadge(progress.status.rawValue)
        }
    }
}

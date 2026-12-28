import SwiftUI

/// World-level progression indicator showing completed steps out of total scenarios.
public struct WorldProgressIndicator: View {
    private let worldTitle: String
    private let completedSteps: Int
    private let totalSteps: Int

    public init(
        worldTitle: String,
        completedSteps: Int,
        totalSteps: Int
    ) {
        self.worldTitle = worldTitle
        self.totalSteps = max(1, totalSteps)
        self.completedSteps = min(max(0, completedSteps), max(1, totalSteps))
    }

    private var progress: Double {
        Double(completedSteps) / Double(totalSteps)
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(worldTitle)
                    .moneyverseTypography(.metadataLabel)
                    .foregroundStyle(SemanticColors.textSecondary)

                Spacer()

                Text("\(completedSteps) of \(totalSteps)")
                    .moneyverseTypography(.timestamp)
                    .foregroundStyle(SemanticColors.textPrimary)
            }

            LinearProgressBar(progress: progress, label: "\(worldTitle) progress")
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(worldTitle) progress")
        .accessibilityValue("\(completedSteps) of \(totalSteps) completed")
    }
}

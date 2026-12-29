import SwiftUI

/// Interactive world summary card used on the Dashboard and World selection surfaces.
public struct WorldCard: View {
    private let title: String
    private let subtitle: String
    private let systemImage: String
    private let statusText: String
    private let progress: Double?
    private let action: () -> Void

    public init(
        title: String,
        subtitle: String,
        systemImage: String,
        statusText: String = "Integration Placeholder",
        progress: Double? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.statusText = statusText
        self.progress = progress
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            ElevatedCard(padding: 18) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: systemImage)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(SemanticColors.accent)
                            .moneyverseBreathing(minScale: 0.94, maxScale: 1.08, duration: 2.8)
                            .accessibilityHidden(true)

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(SemanticColors.textSecondary)
                            .moneyverseFloating(amplitude: 1.5, duration: 2.4)
                            .accessibilityHidden(true)
                    }

                    Text(title)
                        .moneyverseTypography(.sectionHeading)
                        .foregroundStyle(SemanticColors.textPrimary)

                    Text(subtitle)
                        .moneyverseTypography(.bodySecondary)
                        .foregroundStyle(SemanticColors.textSecondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    if let progress {
                        LinearProgressBar(progress: progress, label: title)
                    }

                    Text(statusText)
                        .moneyverseTypography(.metadataLabel)
                        .foregroundStyle(SemanticColors.textTertiary)
                }
            }
        }
        .buttonStyle(PressFeedbackButtonStyle())
        .accessibleCardElement(
            label: "\(title): \(subtitle)",
            value: statusText,
            hint: "Opens \(title).",
            isButton: true
        )
    }
}

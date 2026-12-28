import SwiftUI

/// Secondary bordered button for supporting actions, back navigation, and non-destructive resets.
public struct SecondaryButton: View {
    private let title: String
    private let systemImage: String?
    private let isDestructive: Bool
    private let isEnabled: Bool
    private let isLoading: Bool
    private let action: () -> Void

    public init(
        _ title: String,
        systemImage: String? = nil,
        isDestructive: Bool = false,
        isEnabled: Bool = true,
        isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.isDestructive = isDestructive
        self.isEnabled = isEnabled
        self.isLoading = isLoading
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .tint(foregroundColor)
                        .accessibilityHidden(true)
                } else if let systemImage {
                    Image(systemName: systemImage)
                        .font(.subheadline.weight(.medium))
                        .accessibilityHidden(true)
                }

                Text(title)
                    .font(FontStyles.bodyPrimary)
            }
            .foregroundStyle(foregroundColor)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .frame(minWidth: AccessibilityConstants.minTapTargetSize, minHeight: AccessibilityConstants.secondaryButtonMinHeight)
            .background(SemanticColors.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(
                        isDestructive ? SemanticColors.negative.opacity(0.45) : SemanticColors.border,
                        lineWidth: 1
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(PressFeedbackButtonStyle())
        .disabled(!isEnabled || isLoading)
        .opacity(isEnabled ? 1.0 : 0.48)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isButton)
    }

    private var foregroundColor: Color {
        isDestructive ? SemanticColors.negative : SemanticColors.textPrimary
    }
}

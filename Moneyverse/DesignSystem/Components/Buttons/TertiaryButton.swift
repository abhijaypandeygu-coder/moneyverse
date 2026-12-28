import SwiftUI

/// Lightweight text-only button for subtle actions such as "Skip" or "Learn More".
public struct TertiaryButton: View {
    private let title: String
    private let systemImage: String?
    private let isEnabled: Bool
    private let action: () -> Void

    public init(
        _ title: String,
        systemImage: String? = nil,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.isEnabled = isEnabled
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(title)
                    .font(FontStyles.bodyPrimary)

                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.subheadline.weight(.medium))
                        .accessibilityHidden(true)
                }
            }
            .foregroundStyle(SemanticColors.secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .accessibleTapTarget()
        }
        .buttonStyle(PressFeedbackButtonStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1.0 : 0.45)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isButton)
    }
}

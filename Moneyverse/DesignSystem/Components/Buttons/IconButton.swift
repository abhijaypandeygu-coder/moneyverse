import SwiftUI

/// Circular/rounded SF Symbol icon button guaranteeing a minimum 44x44 pt hit target.
public struct IconButton: View {
    private let systemImage: String
    private let accessibilityLabel: String
    private let tint: Color
    private let isEnabled: Bool
    private let action: () -> Void

    public init(
        systemImage: String,
        accessibilityLabel: String,
        tint: Color = SemanticColors.textPrimary,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.systemImage = systemImage
        self.accessibilityLabel = accessibilityLabel
        self.tint = tint
        self.isEnabled = isEnabled
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.body.weight(.semibold))
                .foregroundStyle(tint)
                .frame(
                    width: AccessibilityConstants.minTapTargetSize,
                    height: AccessibilityConstants.minTapTargetSize
                )
                .background(SemanticColors.surface)
                .overlay(
                    Circle()
                        .stroke(SemanticColors.border, lineWidth: 1)
                )
                .clipShape(Circle())
        }
        .buttonStyle(PressFeedbackButtonStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1.0 : 0.45)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityAddTraits(.isButton)
    }
}

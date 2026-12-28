import SwiftUI

/// Compact navigation action button for toolbars, headers, and preview links.
public struct NavigationActionButton: View {
    private let title: String
    private let systemImage: String
    private let action: () -> Void

    public init(
        _ title: String,
        systemImage: String,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: systemImage)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(SemanticColors.accent)
                    .accessibilityHidden(true)

                Text(title)
                    .font(FontStyles.navigationLabel)
                    .foregroundStyle(SemanticColors.textPrimary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .accessibleTapTarget(minHeight: 44)
            .background(SemanticColors.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(SemanticColors.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(PressFeedbackButtonStyle())
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isButton)
    }
}

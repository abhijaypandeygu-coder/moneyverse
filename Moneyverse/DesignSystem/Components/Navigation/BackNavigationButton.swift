import SwiftUI

/// Standardized back navigation control meeting minimum 44x44 pt hit target.
public struct BackNavigationButton: View {
    private let title: String?
    private let action: () -> Void

    public init(title: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: "chevron.left")
                    .font(.body.weight(.semibold))
                    .accessibilityHidden(true)

                if let title {
                    Text(title)
                        .font(FontStyles.bodyPrimary)
                }
            }
            .foregroundStyle(SemanticColors.textPrimary)
            .padding(.horizontal, title == nil ? 0 : 12)
            .accessibleTapTarget()
            .background(SemanticColors.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(SemanticColors.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(PressFeedbackButtonStyle())
        .accessibilityLabel(title ?? "Back")
        .accessibilityAddTraits(.isButton)
    }
}

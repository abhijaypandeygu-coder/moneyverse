import SwiftUI

/// Base editorial card container with adaptive surface, subtle border, and consistent padding.
public struct StandardCard<Content: View>: View {
    private let padding: CGFloat
    private let borderColor: Color
    private let backgroundColor: Color
    private let content: Content

    public init(
        padding: CGFloat = 18,
        borderColor: Color = SemanticColors.border,
        backgroundColor: Color = SemanticColors.surface,
        @ViewBuilder content: () -> Content
    ) {
        self.padding = padding
        self.borderColor = borderColor
        self.backgroundColor = backgroundColor
        self.content = content()
    }

    public var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(backgroundColor)
            .overlay(
                RoundedRectangle(cornerRadius: AccessibilityConstants.cardCornerRadius, style: .continuous)
                    .stroke(borderColor, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: AccessibilityConstants.cardCornerRadius, style: .continuous))
    }
}

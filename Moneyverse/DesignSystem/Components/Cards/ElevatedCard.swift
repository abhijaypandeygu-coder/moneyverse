import SwiftUI

/// Elevated card container with restrained shadow depth for featured surfaces.
public struct ElevatedCard<Content: View>: View {
    private let padding: CGFloat
    private let content: Content

    public init(
        padding: CGFloat = 20,
        @ViewBuilder content: () -> Content
    ) {
        self.padding = padding
        self.content = content()
    }

    public var body: some View {
        StandardCard(
            padding: padding,
            borderColor: SemanticColors.border,
            backgroundColor: SemanticColors.surfaceElevated
        ) {
            content
        }
        .moneyverseOrbitBorder(duration: 12.0, opacity: 0.28)
        .shadow(color: BrandColors.navy.opacity(0.08), radius: 12, x: 0, y: 4)
    }
}

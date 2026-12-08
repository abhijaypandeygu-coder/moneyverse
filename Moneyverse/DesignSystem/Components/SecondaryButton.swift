import SwiftUI

/// Secondary editorial button for back, skip, and non-destructive actions.
public struct SecondaryButton: View {
    private enum Layout {
        static let minHeight: CGFloat = 48
        static let cornerRadius: CGFloat = 12
        static let horizontalPadding: CGFloat = 18
        static let verticalPadding: CGFloat = 12
    }

    private let title: String
    private let systemImage: String?
    private let isDestructive: Bool
    private let action: () -> Void

    public init(
        _ title: String,
        systemImage: String? = nil,
        isDestructive: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.isDestructive = isDestructive
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.subheadline.weight(.medium))
                        .accessibilityHidden(true)
                }

                Text(title)
                    .font(AppTypography.bodyMedium)
            }
            .foregroundStyle(isDestructive ? AppColors.riskCoral : AppColors.primaryText)
            .padding(.horizontal, Layout.horizontalPadding)
            .padding(.vertical, Layout.verticalPadding)
            .frame(minHeight: Layout.minHeight)
            .background(AppColors.secondarySurface)
            .overlay(
                RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous)
                    .stroke(
                        isDestructive ? AppColors.riskCoral.opacity(0.45) : AppColors.borderSubtle,
                        lineWidth: 1
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isButton)
    }
}

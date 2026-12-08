import SwiftUI

/// Primary call-to-action button with accessible tap target, Dynamic Type support,
/// and consistent MONEYVERSE styling.
public struct PrimaryButton: View {
    private enum Layout {
        static let minHeight: CGFloat = 54
        static let cornerRadius: CGFloat = 14
        static let horizontalPadding: CGFloat = 24
        static let verticalPadding: CGFloat = 14
    }

    public enum Style {
        case goldOnDark
        case navyAdaptive
    }

    private let title: String
    private let systemImage: String?
    private let style: Style
    private let isEnabled: Bool
    private let action: () -> Void

    public init(
        _ title: String,
        systemImage: String? = nil,
        style: Style = .navyAdaptive,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.style = style
        self.isEnabled = isEnabled
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Text(title)
                    .font(AppTypography.buttonLabel)
                    .multilineTextAlignment(.center)

                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.subheadline.weight(.semibold))
                        .accessibilityHidden(true)
                }
            }
            .foregroundStyle(foregroundColor)
            .padding(.horizontal, Layout.horizontalPadding)
            .padding(.vertical, Layout.verticalPadding)
            .frame(maxWidth: .infinity, minHeight: Layout.minHeight)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1.0 : 0.48)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isButton)
    }

    private var foregroundColor: Color {
        switch style {
        case .goldOnDark:
            return AppColors.onGoldText
        case .navyAdaptive:
            return AppColors.backgroundIvory
        }
    }

    private var backgroundColor: Color {
        switch style {
        case .goldOnDark:
            return AppColors.accentGold
        case .navyAdaptive:
            return AppColors.backgroundNavy
        }
    }
}

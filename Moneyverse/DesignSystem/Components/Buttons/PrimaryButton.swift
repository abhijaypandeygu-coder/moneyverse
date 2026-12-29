import SwiftUI

/// Primary call-to-action button supporting loading state, optional icon,
/// PressFeedbackButtonStyle, and minimum 44x44 pt accessible tap target.
public struct PrimaryButton: View {
    public enum Style {
        case goldOnDark
        case navyAdaptive
    }

    private let title: String
    private let systemImage: String?
    private let style: Style
    private let isEnabled: Bool
    private let isLoading: Bool
    private let action: () -> Void

    public init(
        _ title: String,
        systemImage: String? = nil,
        style: Style = .navyAdaptive,
        isEnabled: Bool = true,
        isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.style = style
        self.isEnabled = isEnabled
        self.isLoading = isLoading
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if isLoading {
                    ProgressView()
                        .tint(foregroundColor)
                        .accessibilityHidden(true)
                }

                Text(title)
                    .font(FontStyles.buttonLabel)
                    .multilineTextAlignment(.center)

                if let systemImage, !isLoading {
                    Image(systemName: systemImage)
                        .font(.subheadline.weight(.semibold))
                        .accessibilityHidden(true)
                }
            }
            .foregroundStyle(foregroundColor)
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: AccessibilityConstants.primaryButtonMinHeight)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .moneyverseShimmer(duration: 3.4, opacity: isEnabled && !isLoading ? 0.22 : 0.0)
        }
        .buttonStyle(PressFeedbackButtonStyle())
        .disabled(!isEnabled || isLoading)
        .opacity(isEnabled ? 1.0 : 0.48)
        .accessibilityLabel(title)
        .accessibilityValue(isLoading ? "Loading" : "")
        .accessibilityAddTraits(.isButton)
    }

    private var foregroundColor: Color {
        switch style {
        case .goldOnDark:
            return SemanticColors.onGold
        case .navyAdaptive:
            return Color(adaptiveLight: BrandColors.ivory, dark: BrandColors.navy)
        }
    }

    private var backgroundColor: Color {
        switch style {
        case .goldOnDark:
            return BrandColors.gold
        case .navyAdaptive:
            return Color(adaptiveLight: BrandColors.navy, dark: BrandColors.gold)
        }
    }
}

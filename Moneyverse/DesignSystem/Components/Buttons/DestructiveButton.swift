import SwiftUI

/// High-emphasis destructive button for irreversible actions such as full application reset.
public struct DestructiveButton: View {
    private let title: String
    private let systemImage: String?
    private let isEnabled: Bool
    private let isLoading: Bool
    private let action: () -> Void

    public init(
        _ title: String,
        systemImage: String? = "trash",
        isEnabled: Bool = true,
        isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.isEnabled = isEnabled
        self.isLoading = isLoading
        self.action = action
    }

    public var body: some View {
        Button(role: .destructive, action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .tint(BrandColors.ivory)
                        .accessibilityHidden(true)
                } else if let systemImage {
                    Image(systemName: systemImage)
                        .font(.subheadline.weight(.semibold))
                        .accessibilityHidden(true)
                }

                Text(title)
                    .font(FontStyles.buttonLabel)
            }
            .foregroundStyle(BrandColors.ivory)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: AccessibilityConstants.secondaryButtonMinHeight)
            .background(SemanticColors.negative)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(PressFeedbackButtonStyle())
        .disabled(!isEnabled || isLoading)
        .opacity(isEnabled ? 1.0 : 0.48)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isButton)
    }
}

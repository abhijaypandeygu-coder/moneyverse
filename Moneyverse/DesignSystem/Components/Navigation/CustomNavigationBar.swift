import SwiftUI

/// Consistent editorial top bar for screens using custom navigation chrome.
public struct CustomNavigationBar<Trailing: View>: View {
    private let title: String
    private let subtitle: String?
    private let onBack: (() -> Void)?
    private let trailing: Trailing

    public init(
        title: String,
        subtitle: String? = nil,
        onBack: (() -> Void)? = nil,
        @ViewBuilder trailing: () -> Trailing = { EmptyView() }
    ) {
        self.title = title
        self.subtitle = subtitle
        self.onBack = onBack
        self.trailing = trailing()
    }

    public var body: some View {
        HStack(spacing: 12) {
            if let onBack {
                BackNavigationButton(action: onBack)
            }

            VStack(alignment: .leading, spacing: 2) {
                if let subtitle {
                    Text(subtitle)
                        .moneyverseTypography(.metadataLabel)
                        .foregroundStyle(SemanticColors.accent)
                }

                Text(title)
                    .moneyverseTypography(.sectionHeading)
                    .foregroundStyle(SemanticColors.textPrimary)
                    .accessibilityAddTraits(.isHeader)
            }

            Spacer(minLength: 8)

            trailing
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
}

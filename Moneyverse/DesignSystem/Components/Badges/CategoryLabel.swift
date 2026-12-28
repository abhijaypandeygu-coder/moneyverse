import SwiftUI

/// Editorial uppercase category label with optional SF Symbol icon.
public struct CategoryLabel: View {
    private let title: String
    private let systemImage: String?
    private let tint: Color

    public init(
        _ title: String,
        systemImage: String? = nil,
        tint: Color = SemanticColors.accent
    ) {
        self.title = title
        self.systemImage = systemImage
        self.tint = tint
    }

    public var body: some View {
        HStack(spacing: 6) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(tint)
                    .accessibilityHidden(true)
            }

            Text(title)
                .moneyverseTypography(.metadataLabel)
                .foregroundStyle(tint)
        }
        .accessibilityElement(children: .combine)
    }
}

import SwiftUI

/// Editorial information card for educational context, simulation notices, and definitions.
public struct InformationCard: View {
    private let title: String
    private let message: String
    private let systemImage: String
    private let badgeText: String?

    public init(
        title: String,
        message: String,
        systemImage: String = "info.circle.fill",
        badgeText: String? = nil
    ) {
        self.title = title
        self.message = message
        self.systemImage = systemImage
        self.badgeText = badgeText
    }

    public var body: some View {
        StandardCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    Image(systemName: systemImage)
                        .font(.headline)
                        .foregroundStyle(SemanticColors.informational)
                        .accessibilityHidden(true)

                    Text(title)
                        .moneyverseTypography(.cardTitle)
                        .foregroundStyle(SemanticColors.textPrimary)

                    Spacer(minLength: 8)

                    if let badgeText {
                        InformationBadge(badgeText)
                    }
                }

                Text(message)
                    .moneyverseTypography(.bodySecondary)
                    .foregroundStyle(SemanticColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibleCardElement(label: "\(title). \(message)")
    }
}

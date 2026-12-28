import SwiftUI

/// Compact supporting metric card subordinate to the primary Cash Balance card.
public struct FinancialMetricCard: View {
    private let title: String
    private let formattedValue: String
    private let footnote: String?
    private let badgeText: String?
    private let badgeTone: StatusBadge.Tone

    public init(
        title: String,
        formattedValue: String,
        footnote: String? = nil,
        badgeText: String? = nil,
        badgeTone: StatusBadge.Tone = .neutral
    ) {
        self.title = title
        self.formattedValue = formattedValue
        self.footnote = footnote
        self.badgeText = badgeText
        self.badgeTone = badgeTone
    }

    public var body: some View {
        StandardCard(padding: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(title)
                        .moneyverseTypography(.metadataLabel)
                        .foregroundStyle(SemanticColors.textSecondary)

                    Spacer(minLength: 6)

                    if let badgeText {
                        StatusBadge(badgeText, tone: badgeTone)
                    }
                }

                Text(formattedValue)
                    .moneyverseTypography(.currencyBalance)
                    .foregroundStyle(SemanticColors.textPrimary)

                if let footnote {
                    Text(footnote)
                        .moneyverseTypography(.caption)
                        .foregroundStyle(SemanticColors.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .accessibleCardElement(label: title, value: formattedValue)
    }
}

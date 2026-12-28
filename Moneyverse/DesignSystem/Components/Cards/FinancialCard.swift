import SwiftUI

/// Displays a primary financial metric with monospaced digits, optional delta indicator,
/// and VoiceOver-friendly financial grouping.
public struct FinancialCard: View {
    private let title: String
    private let formattedAmount: String
    private let subtitle: String?
    private let deltaText: String?
    private let deltaDirection: FinancialIndicator.Direction

    public init(
        title: String,
        formattedAmount: String,
        subtitle: String? = nil,
        deltaText: String? = nil,
        deltaDirection: FinancialIndicator.Direction = .neutral
    ) {
        self.title = title
        self.formattedAmount = formattedAmount
        self.subtitle = subtitle
        self.deltaText = deltaText
        self.deltaDirection = deltaDirection
    }

    public var body: some View {
        ElevatedCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center) {
                    Text(title)
                        .moneyverseTypography(.metadataLabel)
                        .foregroundStyle(SemanticColors.textSecondary)

                    Spacer(minLength: 8)

                    if let deltaText {
                        FinancialIndicator(deltaText, direction: deltaDirection)
                    }
                }

                Text(formattedAmount)
                    .moneyverseTypography(.balanceLarge)
                    .foregroundStyle(SemanticColors.textPrimary)

                if let subtitle {
                    Text(subtitle)
                        .moneyverseTypography(.bodySecondary)
                        .foregroundStyle(SemanticColors.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .accessibleCardElement(
            label: title,
            value: deltaText.map { "\(formattedAmount), change \($0)" } ?? formattedAmount
        )
    }
}

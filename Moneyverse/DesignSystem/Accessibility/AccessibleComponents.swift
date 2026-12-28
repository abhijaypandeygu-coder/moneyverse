import SwiftUI

/// Accessible financial key-value row with semantic icon + text (never relying on color alone)
/// and Dynamic Type-friendly layout.
public struct AccessibleFinancialRow: View {
    public enum Sentiment: Equatable, Sendable {
        case neutral
        case positive
        case negative

        var iconName: String {
            switch self {
            case .neutral: return "equal.circle"
            case .positive: return "arrow.up.right.circle.fill"
            case .negative: return "arrow.down.right.circle.fill"
            }
        }

        var spokenSentiment: String? {
            switch self {
            case .neutral: return nil
            case .positive: return "positive impact"
            case .negative: return "negative impact"
            }
        }

        var color: Color {
            switch self {
            case .neutral: return SemanticColors.textPrimary
            case .positive: return SemanticColors.positive
            case .negative: return SemanticColors.negative
            }
        }
    }

    private let title: String
    private let value: String
    private let sentiment: Sentiment

    public init(title: String, value: String, sentiment: Sentiment = .neutral) {
        self.title = title
        self.value = value
        self.sentiment = sentiment
    }

    public var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                titleLabel
                Spacer(minLength: 8)
                valueCluster
            }

            VStack(alignment: .leading, spacing: 6) {
                titleLabel
                valueCluster
            }
        }
        .accessibleFinancialValue(
            label: title,
            formattedAmount: value,
            sentimentDescription: sentiment.spokenSentiment
        )
    }

    private var titleLabel: some View {
        Text(title)
            .moneyverseTypography(.bodySecondary)
            .foregroundStyle(SemanticColors.textSecondary)
    }

    private var valueCluster: some View {
        HStack(spacing: 6) {
            if sentiment != .neutral {
                Image(systemName: sentiment.iconName)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(sentiment.color)
                    .accessibilityHidden(true)
            }

            Text(value)
                .moneyverseTypography(.currencyLineItem)
                .foregroundStyle(sentiment.color)
        }
    }
}

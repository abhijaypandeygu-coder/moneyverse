import SwiftUI

/// Analytical takeaway card highlighting a key lesson or Ripple Effect insight.
public struct InsightCard: View {
    public enum Sentiment {
        case neutral
        case positive
        case risk

        var accentColor: Color {
            switch self {
            case .neutral: return SemanticColors.accent
            case .positive: return SemanticColors.positive
            case .risk: return SemanticColors.negative
            }
        }

        var iconName: String {
            switch self {
            case .neutral: return "sparkles"
            case .positive: return "lightbulb.fill"
            case .risk: return "exclamationmark.shield.fill"
            }
        }
    }

    private let category: String
    private let title: String
    private let explanation: String
    private let sentiment: Sentiment

    public init(
        category: String,
        title: String,
        explanation: String,
        sentiment: Sentiment = .neutral
    ) {
        self.category = category
        self.title = title
        self.explanation = explanation
        self.sentiment = sentiment
    }

    public var body: some View {
        StandardCard(borderColor: sentiment.accentColor.opacity(0.35)) {
            VStack(alignment: .leading, spacing: 10) {
                CategoryLabel(category, systemImage: sentiment.iconName, tint: sentiment.accentColor)

                Text(title)
                    .moneyverseTypography(.cardTitle)
                    .foregroundStyle(SemanticColors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                Text(explanation)
                    .moneyverseTypography(.bodySecondary)
                    .foregroundStyle(SemanticColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibleCardElement(label: "\(category): \(title). \(explanation)")
    }
}

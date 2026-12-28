import SwiftUI

/// Visual 0-100 circular gauge and semantic category badge for Financial Stability.
public struct StabilityScoreIndicator: View {
    private let stability: FinancialStability

    public init(stability: FinancialStability) {
        self.stability = stability
    }

    public var body: some View {
        HStack(spacing: 16) {
            CircularProgressIndicator(
                progress: Double(stability.score) / 100.0,
                label: "Stability score",
                size: 68,
                lineWidth: 7,
                tint: categoryColor,
                showsPercentage: false
            )
            .overlay {
                Text("\(stability.score)")
                    .moneyverseTypography(.currencyLineItem)
                    .foregroundStyle(SemanticColors.textPrimary)
            }

            VStack(alignment: .leading, spacing: 6) {
                StatusBadge(stability.category.rawValue, systemImage: categoryIcon, tone: badgeTone)

                Text(stability.category.summaryDescription)
                    .moneyverseTypography(.bodySecondary)
                    .foregroundStyle(SemanticColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var categoryColor: Color {
        switch stability.category {
        case .stable: return SemanticColors.positive
        case .balanced: return SemanticColors.accent
        case .vulnerable: return SemanticColors.warning
        case .critical: return SemanticColors.negative
        }
    }

    private var badgeTone: StatusBadge.Tone {
        switch stability.category {
        case .stable: return .positive
        case .balanced: return .informational
        case .vulnerable: return .warning
        case .critical: return .negative
        }
    }

    private var categoryIcon: String {
        switch stability.category {
        case .stable: return "checkmark.shield.fill"
        case .balanced: return "shield.lefthalf.filled"
        case .vulnerable: return "exclamationmark.shield.fill"
        case .critical: return "xmark.shield.fill"
        }
    }
}

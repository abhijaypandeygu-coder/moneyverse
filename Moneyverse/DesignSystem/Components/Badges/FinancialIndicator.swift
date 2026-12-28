import SwiftUI

/// Compact directional indicator for financial deltas (+ / - / neutral) using monospaced digits.
public struct FinancialIndicator: View {
    public enum Direction: Equatable, Sendable {
        case positive
        case negative
        case neutral

        var iconName: String {
            switch self {
            case .positive: return "arrow.up.right"
            case .negative: return "arrow.down.right"
            case .neutral: return "minus"
            }
        }

        var tint: Color {
            switch self {
            case .positive: return SemanticColors.positive
            case .negative: return SemanticColors.negative
            case .neutral: return SemanticColors.textSecondary
            }
        }

        var spokenDirection: String {
            switch self {
            case .positive: return "increase"
            case .negative: return "decrease"
            case .neutral: return "unchanged"
            }
        }
    }

    private let formattedValue: String
    private let direction: Direction

    public init(_ formattedValue: String, direction: Direction) {
        self.formattedValue = formattedValue
        self.direction = direction
    }

    public var body: some View {
        HStack(spacing: 4) {
            Image(systemName: direction.iconName)
                .font(.caption2.weight(.bold))
                .accessibilityHidden(true)

            Text(formattedValue)
                .moneyverseTypography(.financialDelta)
        }
        .foregroundStyle(direction.tint)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(direction.tint.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(formattedValue), \(direction.spokenDirection)")
    }
}

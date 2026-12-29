import SwiftUI

/// Generic semantic status pill with icon and text (never relying on color alone).
public struct StatusBadge: View {
    public enum Tone: Equatable, Sendable {
        case neutral
        case positive
        case negative
        case warning
        case informational

        var tint: Color {
            switch self {
            case .neutral: return SemanticColors.textSecondary
            case .positive: return SemanticColors.positive
            case .negative: return SemanticColors.negative
            case .warning: return SemanticColors.warning
            case .informational: return SemanticColors.informational
            }
        }

        var defaultIcon: String {
            switch self {
            case .neutral: return "circle.fill"
            case .positive: return "checkmark.circle.fill"
            case .negative: return "exclamationmark.triangle.fill"
            case .warning: return "exclamationmark.circle.fill"
            case .informational: return "info.circle.fill"
            }
        }
    }

    private let title: String
    private let systemImage: String?
    private let tone: Tone

    public init(
        _ title: String,
        systemImage: String? = nil,
        tone: Tone = .neutral
    ) {
        self.title = title
        self.systemImage = systemImage
        self.tone = tone
    }

    public var body: some View {
        HStack(spacing: 5) {
            Image(systemName: systemImage ?? tone.defaultIcon)
                .font(.caption2.weight(.semibold))
                .accessibilityHidden(true)

            Text(title)
                .font(FontStyles.metadataLabel)
        }
        .foregroundStyle(tone.tint)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(tone.tint.opacity(0.14))
        .clipShape(Capsule())
        .moneyverseBreathing(minScale: 0.985, maxScale: 1.02, duration: 3.0)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
    }
}

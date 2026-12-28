import SwiftUI

/// Enumerated typography tokens carrying font, line spacing, and tracking metadata.
public enum TypographyToken: String, CaseIterable, Identifiable, Sendable {
    case appWordmark
    case welcomeHeadline
    case worldHeadline
    case balanceLarge
    case simulationResult
    case screenHeading
    case sectionHeading
    case cardTitle
    case subsectionHeading
    case worldTitle
    case bodyPrimary
    case bodySecondary
    case instruction
    case caption
    case metadataLabel
    case timestamp
    case currencyBalance
    case currencyLineItem
    case percentage
    case financialDelta
    case largeStatistic

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .appWordmark: return "App Wordmark"
        case .welcomeHeadline: return "Welcome Headline"
        case .worldHeadline: return "World Headline"
        case .balanceLarge: return "Balance Large"
        case .simulationResult: return "Simulation Result"
        case .screenHeading: return "Screen Heading"
        case .sectionHeading: return "Section Heading"
        case .cardTitle: return "Card Title"
        case .subsectionHeading: return "Subsection Heading"
        case .worldTitle: return "World Title"
        case .bodyPrimary: return "Body Primary"
        case .bodySecondary: return "Body Secondary"
        case .instruction: return "Instruction"
        case .caption: return "Caption"
        case .metadataLabel: return "Metadata Label"
        case .timestamp: return "Timestamp"
        case .currencyBalance: return "Currency Balance"
        case .currencyLineItem: return "Currency Line Item"
        case .percentage: return "Percentage"
        case .financialDelta: return "Financial Delta"
        case .largeStatistic: return "Large Statistic"
        }
    }

    public var font: Font {
        switch self {
        case .appWordmark: return FontStyles.appWordmark
        case .welcomeHeadline: return FontStyles.welcomeHeadline
        case .worldHeadline: return FontStyles.worldHeadline
        case .balanceLarge: return FontStyles.balanceLarge
        case .simulationResult: return FontStyles.simulationResult
        case .screenHeading: return FontStyles.screenHeading
        case .sectionHeading: return FontStyles.sectionHeading
        case .cardTitle: return FontStyles.cardTitle
        case .subsectionHeading: return FontStyles.subsectionHeading
        case .worldTitle: return FontStyles.worldTitle
        case .bodyPrimary: return FontStyles.bodyPrimary
        case .bodySecondary: return FontStyles.bodySecondary
        case .instruction: return FontStyles.instruction
        case .caption: return FontStyles.caption
        case .metadataLabel: return FontStyles.metadataLabel
        case .timestamp: return FontStyles.timestamp
        case .currencyBalance: return FontStyles.currencyBalance
        case .currencyLineItem: return FontStyles.currencyLineItem
        case .percentage: return FontStyles.percentage
        case .financialDelta: return FontStyles.financialDelta
        case .largeStatistic: return FontStyles.largeStatistic
        }
    }

    public var lineSpacing: CGFloat {
        switch self {
        case .bodyPrimary, .bodySecondary, .instruction:
            return 4
        case .welcomeHeadline, .worldHeadline, .screenHeading:
            return 3
        default:
            return 2
        }
    }

    public var tracking: CGFloat {
        switch self {
        case .appWordmark:
            return 4.0
        case .metadataLabel:
            return 1.4
        default:
            return 0.0
        }
    }

    public var isUppercase: Bool {
        self == .metadataLabel
    }
}

public struct TypographyModifier: ViewModifier {
    let token: TypographyToken

    public func body(content: Content) -> some View {
        content
            .font(token.font)
            .lineSpacing(token.lineSpacing)
            .tracking(token.tracking)
            .textCase(token.isUppercase ? .uppercase : nil)
    }
}

public extension View {
    /// Applies a centralized `TypographyToken` including font, line spacing, and tracking.
    func moneyverseTypography(_ token: TypographyToken) -> some View {
        modifier(TypographyModifier(token: token))
    }
}

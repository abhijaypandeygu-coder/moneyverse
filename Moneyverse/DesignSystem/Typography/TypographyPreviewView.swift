import SwiftUI

/// Reusable typography specimen view displaying MONEYVERSE's full type scale,
/// including editorial headings and monospaced financial figures.
public struct TypographyPreviewView: View {
    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(TypographyToken.allCases) { token in
                VStack(alignment: .leading, spacing: 4) {
                    Text(token.displayName)
                        .moneyverseTypography(.metadataLabel)
                        .foregroundStyle(SemanticColors.textTertiary)

                    Text(sampleText(for: token))
                        .moneyverseTypography(token)
                        .foregroundStyle(SemanticColors.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 4)

                if token != TypographyToken.allCases.last {
                    Divider()
                        .overlay(SemanticColors.divider)
                }
            }
        }
    }

    private func sampleText(for token: TypographyToken) -> String {
        switch token {
        case .appWordmark:
            return "MONEYVERSE"
        case .welcomeHeadline:
            return "Every choice has a cost."
        case .worldHeadline:
            return "SURVIVE: Unexpected Expenses"
        case .balanceLarge:
            return "$12,480.00"
        case .simulationResult:
            return "+$3,940.25 Net Impact"
        case .screenHeading:
            return "Financial Overview"
        case .sectionHeading:
            return "Monthly Allocation"
        case .cardTitle:
            return "Emergency Reserve"
        case .subsectionHeading:
            return "Recommended Buffer"
        case .worldTitle:
            return "RIPPLE"
        case .bodyPrimary:
            return "Explore everyday financial situations and see how each decision shapes your future."
        case .bodySecondary:
            return "All balances and transactions are fictional and intended for educational simulation."
        case .instruction:
            return "Select one of the three branching options below to continue."
        case .caption:
            return "Updated 2 minutes ago in offline simulation"
        case .metadataLabel:
            return "Module 02 • Typography"
        case .timestamp:
            return "2026-12-28 • 16:45"
        case .currencyBalance:
            return "$4,250.50"
        case .currencyLineItem:
            return "-$185.00"
        case .percentage:
            return "+7.42% APY"
        case .financialDelta:
            return "+$420.00 / mo"
        case .largeStatistic:
            return "94.2%"
        }
    }
}

#Preview {
    ScrollView {
        TypographyPreviewView()
            .padding(24)
    }
    .background(SemanticColors.background)
}

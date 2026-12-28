import SwiftUI

/// Inspects the complete MONEYVERSE brand palette and adaptive semantic color tokens.
public struct ColorPreviewView: View {
    private let brandSwatches: [(name: String, hex: String, color: Color)] = [
        ("Navy", "#101C30", BrandColors.navy),
        ("Ivory", "#F5F1E8", BrandColors.ivory),
        ("Gold", "#D8B56C", BrandColors.gold),
        ("Secondary Gold", "#B89450", BrandColors.secondaryGold),
        ("Positive Green", "#76B99B", BrandColors.positiveGreen),
        ("Risk Coral", "#E59A8D", BrandColors.riskCoral)
    ]

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            SectionHeader("Brand Palette", eyebrow: "Exact Hex Tokens")

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
                ForEach(brandSwatches, id: \.name) { swatch in
                    StandardCard(padding: 12) {
                        VStack(alignment: .leading, spacing: 10) {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(swatch.color)
                                .frame(height: 54)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(SemanticColors.border, lineWidth: 1)
                                )

                            Text(swatch.name)
                                .moneyverseTypography(.cardTitle)
                                .foregroundStyle(SemanticColors.textPrimary)

                            Text(swatch.hex)
                                .moneyverseTypography(.timestamp)
                                .foregroundStyle(SemanticColors.textSecondary)
                        }
                    }
                }
            }

            SectionHeader("Semantic Colors", eyebrow: "Adaptive Tokens")

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
                ForEach(ColorToken.allCases) { token in
                    StandardCard(padding: 12) {
                        HStack(spacing: 12) {
                            Circle()
                                .fill(token.color)
                                .frame(width: 28, height: 28)
                                .overlay(Circle().stroke(SemanticColors.border, lineWidth: 1))

                            Text(token.displayName)
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textPrimary)
                                .lineLimit(2)

                            Spacer(minLength: 0)
                        }
                    }
                }
            }
        }
    }
}

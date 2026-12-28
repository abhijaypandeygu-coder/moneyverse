import SwiftUI

/// Demonstrates live appearance switching (System/Light/Dark), side-by-side comparison,
/// and accessible financial row rendering.
public struct ThemePreviewView: View {
    @Bindable var appearanceManager: AppearanceManager

    public init(appearanceManager: AppearanceManager) {
        self.appearanceManager = appearanceManager
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            SectionHeader("Appearance Mode", eyebrow: "Persisted Across Launches")

            StandardCard {
                VStack(alignment: .leading, spacing: 14) {
                    Picker("Appearance", selection: $appearanceManager.themeMode) {
                        ForEach(ThemeMode.allCases) { mode in
                            Label(mode.displayName, systemImage: mode.systemImage)
                                .tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text("Active preference: \(appearanceManager.themeMode.displayName)")
                        .moneyverseTypography(.bodySecondary)
                        .foregroundStyle(SemanticColors.textSecondary)
                }
            }

            SectionHeader("Side-by-Side Comparison", eyebrow: "Light & Dark Parity")

            HStack(spacing: 12) {
                sampleComparisonCard(title: "Light", scheme: .light)
                sampleComparisonCard(title: "Dark", scheme: .dark)
            }

            SectionHeader("Accessibility Rows", eyebrow: "VoiceOver & Dynamic Type")

            StandardCard {
                VStack(spacing: 12) {
                    AccessibleFinancialRow(title: "Monthly Savings", value: "+$450.00", sentiment: .positive)
                    Divider().overlay(SemanticColors.divider)
                    AccessibleFinancialRow(title: "Unexpected Repair", value: "-$320.00", sentiment: .negative)
                    Divider().overlay(SemanticColors.divider)
                    AccessibleFinancialRow(title: "Baseline Budget", value: "$2,100.00", sentiment: .neutral)
                }
            }
        }
    }

    private func sampleComparisonCard(title: String, scheme: ColorScheme) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .moneyverseTypography(.metadataLabel)
                .foregroundStyle(SemanticColors.accent)

            Text("$8,420.00")
                .moneyverseTypography(.currencyBalance)
                .foregroundStyle(SemanticColors.textPrimary)

            SuccessBadge("Balanced")
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SemanticColors.surface)
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(SemanticColors.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .environment(\.colorScheme, scheme)
    }
}

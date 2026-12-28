import SwiftUI

/// Interactive Financial Stability card opening a detailed educational breakdown sheet.
public struct StabilityOverviewCard: View {
    private let stability: FinancialStability
    private let onInspectDetails: () -> Void

    public init(stability: FinancialStability, onInspectDetails: @escaping () -> Void) {
        self.stability = stability
        self.onInspectDetails = onInspectDetails
    }

    public var body: some View {
        Button(action: onInspectDetails) {
            ElevatedCard {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        CategoryLabel("Financial Stability", systemImage: "waveform.path.ecg")
                        Spacer()
                        Text(stability.trend.rawValue)
                            .moneyverseTypography(.caption)
                            .foregroundStyle(SemanticColors.textSecondary)
                    }

                    StabilityScoreIndicator(stability: stability)

                    HStack {
                        Text("Tap to inspect score factors and recommendations")
                            .moneyverseTypography(.caption)
                            .foregroundStyle(SemanticColors.secondary)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(SemanticColors.secondary)
                            .accessibilityHidden(true)
                    }
                }
            }
        }
        .buttonStyle(PressFeedbackButtonStyle())
        .accessibleCardElement(
            label: "Financial Stability: \(stability.score) out of 100, \(stability.category.rawValue)",
            value: stability.trend.rawValue,
            hint: "Opens stability score breakdown and recommendations.",
            isButton: true
        )
    }
}

/// Educational breakdown sheet explaining the 0-100 stability score without judgment.
public struct StabilityExplanationSheet: View {
    private let stability: FinancialStability
    @Environment(\.dismiss) private var dismiss

    public init(stability: FinancialStability) {
        self.stability = stability
    }

    public var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    ElevatedCard {
                        VStack(alignment: .leading, spacing: 14) {
                            StabilityScoreIndicator(stability: stability)

                            Divider().overlay(SemanticColors.divider)

                            HStack {
                                Text("Trend")
                                    .moneyverseTypography(.bodySecondary)
                                    .foregroundStyle(SemanticColors.textSecondary)
                                Spacer()
                                Text(trendDescription)
                                    .moneyverseTypography(.bodyPrimary)
                                    .foregroundStyle(SemanticColors.textPrimary)
                            }
                        }
                    }

                    if !stability.positiveFactors.isEmpty {
                        factorSection(
                            title: "Factors Supporting Stability",
                            factors: stability.positiveFactors,
                            tone: .positive
                        )
                    }

                    if !stability.negativeFactors.isEmpty {
                        factorSection(
                            title: "Factors Reducing Stability",
                            factors: stability.negativeFactors,
                            tone: .negative
                        )
                    }

                    if !stability.recommendations.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader("Areas to Strengthen", eyebrow: "Educational Guidance")

                            StandardCard {
                                VStack(alignment: .leading, spacing: 10) {
                                    ForEach(stability.recommendations, id: \.self) { recommendation in
                                        HStack(alignment: .top, spacing: 10) {
                                            Image(systemName: "arrow.right.circle.fill")
                                                .foregroundStyle(SemanticColors.accent)
                                                .accessibilityHidden(true)
                                            Text(recommendation)
                                                .moneyverseTypography(.bodySecondary)
                                                .foregroundStyle(SemanticColors.textPrimary)
                                                .fixedSize(horizontal: false, vertical: true)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(24)
            }
            .moneyverseBackground(.dashboard)
            .navigationTitle("Stability Breakdown")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var trendDescription: String {
        if let delta = stability.scoreDelta, let previous = stability.previousScore {
            let sign = delta > 0 ? "+" : ""
            return "\(stability.trend.rawValue) (\(sign)\(delta) from \(previous))"
        }
        return "Initial baseline — complete decisions to track score trends"
    }

    private func factorSection(
        title: String,
        factors: [StabilityFactor],
        tone: StatusBadge.Tone
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title)

            ForEach(factors) { factor in
                StandardCard(padding: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        StatusBadge(factor.title, tone: tone)
                        Text(factor.detail)
                            .moneyverseTypography(.bodySecondary)
                            .foregroundStyle(SemanticColors.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }
}

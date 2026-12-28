import Charts
import SwiftUI

/// Accessible Swift Charts visualization comparing nominal vs real growth
/// and distinguishing principal, contributions, and earned interest.
public struct GrowthVisualizationView: View {
    private let projection: InvestmentProjection
    private let title: String

    public init(projection: InvestmentProjection, title: String = "Projected Growth Over Time") {
        self.projection = projection
        self.title = title
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ElevatedCard {
                VStack(alignment: .leading, spacing: 14) {
                    SectionHeader(title, eyebrow: "Illustrative Projection — Not Guaranteed")

                    if projection.dataPoints.isEmpty {
                        Text("No projection data available.")
                            .moneyverseTypography(.bodySecondary)
                            .foregroundStyle(SemanticColors.textSecondary)
                    } else {
                        Chart {
                            ForEach(projection.dataPoints) { point in
                                LineMark(
                                    x: .value("Year", point.year),
                                    y: .value("Nominal Value", Double(point.nominalBalance.minorUnits) / 100.0),
                                    series: .value("Series", "Nominal Balance")
                                )
                                .foregroundStyle(BrandColors.gold)
                                .lineStyle(StrokeStyle(lineWidth: 2.5))

                                LineMark(
                                    x: .value("Year", point.year),
                                    y: .value("Real Value", Double(point.realBalance.minorUnits) / 100.0),
                                    series: .value("Series", "Inflation-Adjusted")
                                )
                                .foregroundStyle(BrandColors.positiveGreen)
                                .lineStyle(StrokeStyle(lineWidth: 2.2, dash: [5, 4]))
                            }
                        }
                        .chartYAxis {
                            AxisMarks(position: .leading)
                        }
                        .chartXAxisLabel("Years")
                        .frame(height: 210)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(title)
                        .accessibilityValue(accessibleChartSummary)

                        HStack(spacing: 16) {
                            legendItem(color: BrandColors.gold, title: "Nominal Balance (Solid)")
                            legendItem(color: BrandColors.positiveGreen, title: "Real Value (Dashed)")
                        }
                    }
                }
            }

            contributionBreakdownCard
        }
    }

    private var contributionBreakdownCard: some View {
        StandardCard {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader("Contribution vs Growth Breakdown", eyebrow: "Final Year")

                AccessibleFinancialRow(
                    title: "Initial Principal",
                    value: projection.startingBalance.formatted()
                )
                AccessibleFinancialRow(
                    title: "Additional Contributions",
                    value: projection.totalContributions.formatted()
                )
                AccessibleFinancialRow(
                    title: "Illustrative Growth Earned",
                    value: projection.totalGrowthEarned.formatted(),
                    sentiment: projection.totalGrowthEarned.isPositive ? .positive : .neutral
                )
                Divider().overlay(SemanticColors.divider)
                AccessibleFinancialRow(
                    title: "Final Nominal Balance",
                    value: projection.finalNominalBalance.formatted()
                )
                AccessibleFinancialRow(
                    title: "Final Inflation-Adjusted Value",
                    value: projection.finalRealBalance.formatted()
                )
            }
        }
    }

    private var accessibleChartSummary: String {
        "Starting balance \(projection.startingBalance.formatted()), total contributions \(projection.totalContributions.formatted()), illustrative growth \(projection.totalGrowthEarned.formatted()), final nominal balance \(projection.finalNominalBalance.formatted()), inflation-adjusted value \(projection.finalRealBalance.formatted())."
    }

    private func legendItem(color: Color, title: String) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
                .accessibilityHidden(true)
            Text(title)
                .moneyverseTypography(.caption)
                .foregroundStyle(SemanticColors.textSecondary)
        }
    }
}

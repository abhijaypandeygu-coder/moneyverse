import SwiftUI

/// Interactive signature visualization showing concentric ripple expansion and branching paths.
public struct RippleVisualizationView: View {
    @Bindable var viewModel: RippleViewModel
    private let onCompare: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(viewModel: RippleViewModel, onCompare: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onCompare = onCompare
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Ripple Branch Visualization", eyebrow: "One Origin • Divergent Futures")

            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(BrandColors.navy)
                    .frame(height: 240)

                RippleEffectView(
                    trigger: viewModel.rippleTriggerCount,
                    style: .gold,
                    ringCount: 4,
                    maxDiameter: 210
                )

                VStack(spacing: 18) {
                    Text("ORIGIN DECISION")
                        .moneyverseTypography(.metadataLabel)
                        .foregroundStyle(BrandColors.gold)

                    HStack(spacing: 28) {
                        branchNode(
                            label: "Actual Path",
                            color: BrandColors.gold,
                            subtitle: viewModel.activeComparison?.primaryOutcome.netWorth.formatted() ?? "Baseline"
                        )

                        branchNode(
                            label: "Alternative",
                            color: BrandColors.positiveGreen,
                            subtitle: viewModel.selectedBranch?.resultingSnapshot.netWorth.formatted() ?? "Create Branch"
                        )
                    }
                }
                .padding(20)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Ripple branching timeline visualization")
            .accessibilityValue(accessibleSummary)

            if !viewModel.branches.isEmpty {
                SectionHeader("Alternative Branches (\(viewModel.branches.count))")

                ForEach(viewModel.branches) { branch in
                    let isSelected = viewModel.selectedBranch?.branchID == branch.branchID
                    StandardCard(
                        padding: 14,
                        borderColor: isSelected ? SemanticColors.accent : SemanticColors.border
                    ) {
                        HStack {
                            Button {
                                viewModel.selectBranch(branch)
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(branch.name)
                                        .moneyverseTypography(.cardTitle)
                                        .foregroundStyle(SemanticColors.textPrimary)
                                    Text("Hypothetical Net Worth: \(branch.resultingSnapshot.netWorth.formatted())")
                                        .moneyverseTypography(.caption)
                                        .foregroundStyle(SemanticColors.textSecondary)
                                }
                            }
                            .buttonStyle(.plain)

                            Spacer()

                            IconButton(
                                systemImage: "trash",
                                accessibilityLabel: "Delete branch \(branch.name)",
                                tint: SemanticColors.negative
                            ) {
                                viewModel.deleteBranch(branch)
                            }
                        }
                    }
                }
            }

            PrimaryButton("Compare Futures", systemImage: "arrow.left.arrow.right", action: onCompare)
        }
    }

    private func branchNode(label: String, color: Color, subtitle: String) -> some View {
        VStack(spacing: 6) {
            Circle()
                .fill(color.opacity(0.22))
                .frame(width: 44, height: 44)
                .overlay(Circle().stroke(color, lineWidth: 2))
                .overlay(Circle().fill(color).frame(width: 12, height: 12))

            Text(label)
                .moneyverseTypography(.metadataLabel)
                .foregroundStyle(BrandColors.ivory)

            Text(subtitle)
                .moneyverseTypography(.currencyLineItem)
                .foregroundStyle(color)
        }
    }

    private var accessibleSummary: String {
        if let comp = viewModel.activeComparison {
            return "Actual path net worth \(comp.primaryOutcome.netWorth.formatted()). Alternative path net worth \(comp.alternativeOutcome.netWorth.formatted())."
        }
        return "Create an alternative branch to visualize divergent financial futures."
    }
}

import SwiftUI

/// Interactive signature visualization showing concentric ripple expansion and branching paths.
public struct RippleVisualizationView: View {
    @Bindable var viewModel: RippleViewModel
    private let onCompare: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false

    public init(viewModel: RippleViewModel, onCompare: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onCompare = onCompare
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Ripple Branch Visualization", eyebrow: "One Origin • Divergent Futures")

            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [BrandColors.navy, BrandColors.navyElevated],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(BrandColors.gold.opacity(0.28), lineWidth: 1)
                    )

                VStack(spacing: 18) {
                    Text("ORIGIN DECISION")
                        .moneyverseTypography(.metadataLabel)
                        .foregroundStyle(BrandColors.gold)

                    // Branching vector diagram with zero text overlap
                    ZStack {
                        // Curved connecting branch paths
                        Path { path in
                            path.move(to: CGPoint(x: 150, y: 12))
                            path.addCurve(
                                to: CGPoint(x: 68, y: 98),
                                control1: CGPoint(x: 150, y: 58),
                                control2: CGPoint(x: 68, y: 48)
                            )
                            path.move(to: CGPoint(x: 150, y: 12))
                            path.addCurve(
                                to: CGPoint(x: 232, y: 98),
                                control1: CGPoint(x: 150, y: 58),
                                control2: CGPoint(x: 232, y: 48)
                            )
                        }
                        .stroke(
                            LinearGradient(colors: [BrandColors.gold, BrandColors.positiveGreen], startPoint: .top, endPoint: .bottom),
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [6, 5])
                        )
                        .frame(width: 300, height: 112)

                        // Origin glowing ripple node (top center)
                        ZStack {
                            Circle()
                                .stroke(BrandColors.gold.opacity(pulse ? 0.12 : 0.45), lineWidth: 2)
                                .frame(width: pulse ? 54 : 28, height: pulse ? 54 : 28)
                            Circle()
                                .fill(BrandColors.gold)
                                .frame(width: 14, height: 14)
                                .shadow(color: BrandColors.gold.opacity(0.8), radius: 8)
                        }
                        .offset(y: -44)

                        // Divergent outcome nodes (bottom left & right)
                        HStack(spacing: 84) {
                            branchNode(
                                label: "Actual Path",
                                color: BrandColors.gold,
                                subtitle: viewModel.activeComparison?.primaryOutcome.netWorth.formatted() ?? "Not Set"
                            )

                            branchNode(
                                label: "Alternative",
                                color: BrandColors.positiveGreen,
                                subtitle: viewModel.selectedBranch?.resultingSnapshot.netWorth.formatted() ?? "—"
                            )
                        }
                        .offset(y: 44)
                    }
                    .frame(height: 150)

                    if let comp = viewModel.activeComparison {
                        StatusBadge(
                            "Difference: \(comp.netWorthDifference.formatted(showSign: true))",
                            systemImage: "arrow.left.arrow.right",
                            tone: comp.netWorthDifference.isNegative ? .negative : .positive
                        )
                    } else {
                        Button {
                            viewModel.runGuidedExampleBranch()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "sparkles")
                                Text("Run ₹1,500 Guided What-If")
                                    .font(.subheadline.weight(.bold))
                            }
                            .foregroundStyle(BrandColors.navy)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(BrandColors.gold)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(PressFeedbackButtonStyle())
                    }
                }
                .padding(.vertical, 24)
                .padding(.horizontal, 20)
            }
            .frame(minHeight: 280)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                    pulse = true
                }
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

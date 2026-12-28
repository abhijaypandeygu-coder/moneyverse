import SwiftUI

/// Immutable chronological decision timeline with cross-world consequences and branch triggers.
public struct DecisionTimelineView: View {
    @Bindable var viewModel: RippleViewModel
    private let onContinue: () -> Void

    public init(viewModel: RippleViewModel, onContinue: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onContinue = onContinue
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Original Decision Timeline", eyebrow: "Immutable Actual Path")

            if viewModel.originalTimeline.events.isEmpty {
                InformationCard(
                    title: "No Decisions Recorded Yet",
                    message: "Complete decisions in SURVIVE, DETECT, or GROW to populate your actual timeline. Meanwhile, you can explore the guided ₹1,500 branch example.",
                    badgeText: "Initial State"
                )

                PrimaryButton("Run Guided ₹1,500 Branch", systemImage: "sparkles") {
                    viewModel.runGuidedExampleBranch()
                }
            } else {
                ForEach(viewModel.originalTimeline.events) { event in
                    eventCard(for: event)
                }

                PrimaryButton("View Ripple Visualization", systemImage: "point.3.connected.trianglepath.dotted", action: onContinue)
            }
        }
    }

    private func eventCard(for event: TimelineEvent) -> some View {
        let isExpanded = viewModel.selectedEventID == event.eventID
        let consequences = viewModel.consequences(for: event)

        return ElevatedCard(padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                Button {
                    viewModel.selectedEventID = isExpanded ? nil : event.eventID
                } label: {
                    HStack(alignment: .top, spacing: 10) {
                        RippleTimelinePulse(
                            isActive: isExpanded,
                            tint: event.netWorthChange.isNegative ? BrandColors.riskCoral : BrandColors.gold
                        )

                        VStack(alignment: .leading, spacing: 4) {
                            CategoryLabel("\(event.world.title) • Step \(event.sequencePosition)", systemImage: event.world.systemImage)
                            Text(event.title)
                                .moneyverseTypography(.cardTitle)
                                .foregroundStyle(SemanticColors.textPrimary)
                                .multilineTextAlignment(.leading)
                            Text("Choice: \(event.selectedActionTitle)")
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textSecondary)
                        }

                        Spacer()

                        FinancialIndicator(
                            event.netWorthChange.formatted(showSign: true),
                            direction: event.netWorthChange.isNegative ? .negative : (event.netWorthChange.isPositive ? .positive : .neutral)
                        )
                    }
                    .accessibleTapTarget()
                }
                .buttonStyle(.plain)

                if isExpanded {
                    Divider().overlay(SemanticColors.divider)

                    ForEach(consequences) { consequence in
                        VStack(alignment: .leading, spacing: 4) {
                            StatusBadge(
                                "\(consequence.timing.rawValue): \(consequence.title)",
                                tone: consequence.timing == .crossWorld ? .informational : .neutral
                            )
                            Text(consequence.explanation)
                                .moneyverseTypography(.caption)
                                .foregroundStyle(SemanticColors.textSecondary)
                        }
                    }

                    SecondaryButton("Branch Alternative Future", systemImage: "arrow.triangle.branch") {
                        viewModel.createAlternativeBranch(from: event)
                    }
                }
            }
        }
    }
}

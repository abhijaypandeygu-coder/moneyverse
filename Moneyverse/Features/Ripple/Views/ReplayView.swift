import SwiftUI

/// Isolated deterministic replay viewer with step controls that never mutate original history.
public struct ReplayView: View {
    @Bindable var viewModel: RippleViewModel
    private let onContinue: () -> Void

    public init(viewModel: RippleViewModel, onContinue: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onContinue = onContinue
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Deterministic Replay", eyebrow: "Isolated Read-Only Context")

            InformationBadge(viewModel.replaySession.mode.rawValue, systemImage: "clock.arrow.circlepath")

            if viewModel.originalTimeline.events.isEmpty {
                InformationCard(
                    title: "Nothing to Replay Yet",
                    message: "Complete decisions in SURVIVE, DETECT, or GROW to replay your actual historical timeline."
                )
            } else {
                let events = viewModel.originalTimeline.events
                let index = min(viewModel.replaySession.currentPosition, events.count - 1)
                let current = events[index]

                ElevatedCard {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            CategoryLabel("\(current.world.title) • Step \(index + 1) of \(events.count)")
                            Spacer()
                            StatusBadge(viewModel.replaySession.status.rawValue, tone: .informational)
                        }

                        Text(current.title)
                            .moneyverseTypography(.sectionHeading)
                            .foregroundStyle(SemanticColors.textPrimary)

                        Text("Recorded Choice: \(current.selectedActionTitle)")
                            .moneyverseTypography(.bodyPrimary)
                            .foregroundStyle(SemanticColors.textSecondary)

                        Divider().overlay(SemanticColors.divider)

                        AccessibleFinancialRow(
                            title: "Cash After",
                            value: current.afterSnapshot.cashBalance.formatted()
                        )
                        AccessibleFinancialRow(
                            title: "Savings After",
                            value: current.afterSnapshot.savingsBalance.formatted()
                        )
                        AccessibleFinancialRow(
                            title: "Stability After",
                            value: "\(current.afterSnapshot.stabilityScore)/100"
                        )
                    }
                }

                HStack(spacing: 12) {
                    SecondaryButton("Previous", systemImage: "backward.frame.fill") {
                        viewModel.stepReplayBackward()
                    }
                    SecondaryButton("Restart", systemImage: "arrow.counterclockwise") {
                        viewModel.restartReplay()
                    }
                    SecondaryButton("Next", systemImage: "forward.frame.fill") {
                        viewModel.stepReplayForward()
                    }
                }
            }

            PrimaryButton("Open Reflection Summary", systemImage: "text.book.closed.fill", action: onContinue)
        }
    }
}

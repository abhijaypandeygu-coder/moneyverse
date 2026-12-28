import SwiftUI

/// World 02 — DETECT introduction explaining investigation-based fraud awareness.
public struct DetectIntroductionView: View {
    private let totalMessages: Int
    private let onStartInbox: () -> Void

    public init(totalMessages: Int, onStartInbox: @escaping () -> Void) {
        self.totalMessages = totalMessages
        self.onStartInbox = onStartInbox
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            CategoryLabel("WORLD 02 • DETECT", systemImage: "eye.trianglebadge.exclamationmark")

            Text("Don't trust the message. Investigate the evidence.")
                .moneyverseTypography(.worldHeadline)
                .foregroundStyle(SemanticColors.textPrimary)
                .accessibilityAddTraits(.isHeader)

            ElevatedCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("You will inspect \(totalMessages) simulated communications across SMS, Email, UPI requests, and Reward offers.")
                        .moneyverseTypography(.bodyPrimary)
                        .foregroundStyle(SemanticColors.textPrimary)

                    Text("Examine sender details, inert links, payment requests, and manipulation tactics before classifying each message and choosing a safe response.")
                        .moneyverseTypography(.bodySecondary)
                        .foregroundStyle(SemanticColors.textSecondary)
                }
            }

            InformationCard(
                title: "Safe Offline Simulation",
                message: "All messages, senders, and links are fictional and inert. No real banking, UPI, or external links are used.",
                systemImage: "lock.shield.fill",
                badgeText: "Offline"
            )

            PrimaryButton("Open Simulated Inbox", systemImage: "tray.fill", action: onStartInbox)
        }
    }
}

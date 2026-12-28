import SwiftUI

/// Simulated inbox displaying progressive Level 1-5 communications and investigation status.
public struct DetectInboxView: View {
    private let messages: [SuspiciousMessage]
    private let sessionForMessage: (SuspiciousMessage) -> InvestigationSession
    private let completedCount: Int
    private let awarenessScore: AwarenessScore?
    private let onSelectMessage: (SuspiciousMessage) -> Void
    private let onOpenAwareness: () -> Void

    public init(
        messages: [SuspiciousMessage],
        sessionForMessage: @escaping (SuspiciousMessage) -> InvestigationSession,
        completedCount: Int,
        awarenessScore: AwarenessScore?,
        onSelectMessage: @escaping (SuspiciousMessage) -> Void,
        onOpenAwareness: @escaping () -> Void
    ) {
        self.messages = messages
        self.sessionForMessage = sessionForMessage
        self.completedCount = completedCount
        self.awarenessScore = awarenessScore
        self.onSelectMessage = onSelectMessage
        self.onOpenAwareness = onOpenAwareness
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Simulated Inbox", eyebrow: "\(completedCount) of \(messages.count) Investigated") {
                if awarenessScore != nil {
                    TertiaryButton("Awareness", systemImage: "chart.bar.fill", action: onOpenAwareness)
                }
            }

            LinearProgressBar(
                progress: messages.isEmpty ? 0 : Double(completedCount) / Double(messages.count),
                label: "DETECT investigation progress"
            )

            if let awarenessScore {
                Button(action: onOpenAwareness) {
                    ElevatedCard(padding: 16) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                CategoryLabel("Educational Awareness Score", systemImage: "shield.checkered")
                                Text("\(awarenessScore.overall)/100 • \(awarenessScore.tier.rawValue)")
                                    .moneyverseTypography(.sectionHeading)
                                    .foregroundStyle(SemanticColors.textPrimary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(SemanticColors.secondary)
                                .accessibilityHidden(true)
                        }
                    }
                }
                .buttonStyle(PressFeedbackButtonStyle())
            }

            ForEach(messages) { message in
                let session = sessionForMessage(message)
                Button {
                    onSelectMessage(message)
                } label: {
                    messagePreviewCard(message: message, session: session)
                }
                .buttonStyle(PressFeedbackButtonStyle())
                .accessibleCardElement(
                    label: "\(message.senderName), \(message.channel.rawValue), \(message.difficulty.label)",
                    value: session.status.rawValue,
                    hint: "Opens message for evidence investigation.",
                    isButton: true
                )
            }
        }
    }

    private func messagePreviewCard(message: SuspiciousMessage, session: InvestigationSession) -> some View {
        StandardCard(padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    CategoryLabel(message.channel.rawValue, systemImage: message.channel.systemImage)
                    Spacer()
                    statusBadge(for: session.status)
                }

                Text(message.subject ?? message.senderName)
                    .moneyverseTypography(.cardTitle)
                    .foregroundStyle(SemanticColors.textPrimary)
                    .multilineTextAlignment(.leading)

                Text(message.body)
                    .moneyverseTypography(.bodySecondary)
                    .foregroundStyle(SemanticColors.textSecondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                HStack {
                    Text(message.difficulty.label)
                        .moneyverseTypography(.caption)
                        .foregroundStyle(SemanticColors.textTertiary)
                    Spacer()
                    Text(message.receivedTimestampText)
                        .moneyverseTypography(.timestamp)
                        .foregroundStyle(SemanticColors.textTertiary)
                }
            }
        }
    }

    @ViewBuilder
    private func statusBadge(for status: InvestigationStatus) -> some View {
        switch status {
        case .unopened:
            StatusBadge(status.rawValue, tone: .informational)
        case .inProgress:
            StatusBadge(status.rawValue, tone: .warning)
        case .completed:
            SuccessBadge(status.rawValue)
        }
    }
}

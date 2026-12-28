import SwiftUI

/// Displays the simulated communication alongside interactive Sender, Link, Payment,
/// and Evidence inspection panels.
public struct MessageDetailView: View {
    @Bindable var viewModel: InvestigationViewModel

    public init(viewModel: InvestigationViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(
                viewModel.message.subject ?? viewModel.message.senderName,
                eyebrow: "\(viewModel.message.channel.rawValue) • \(viewModel.message.difficulty.label)"
            )

            senderInspectionCard
            messageContentCard

            if let inertURL = viewModel.message.inertURLDisplay {
                linkInspectionCard(urlText: inertURL)
            }

            if let amount = viewModel.message.paymentRequestAmount {
                paymentRequestCard(amount: amount, reason: viewModel.message.paymentRequestReason)
            }

            evidencePanel

            PrimaryButton(
                "Classify Scam Pattern",
                systemImage: "arrow.right",
                isEnabled: viewModel.inspectedCount > 0 || viewModel.collectedCount > 0
            ) {
                viewModel.advanceToClassification()
            }
            .accessibilityHint(
                viewModel.inspectedCount > 0
                ? "Proceeds to classification."
                : "Inspect at least one evidence item above before classifying."
            )
        }
        .sheet(isPresented: $viewModel.isShowingInertLinkInspector) {
            inertLinkSheet
        }
    }

    private var senderInspectionCard: some View {
        StandardCard(padding: 16) {
            VStack(alignment: .leading, spacing: 6) {
                CategoryLabel("Sender Details", systemImage: "person.text.rectangle")
                Text(viewModel.message.senderName)
                    .moneyverseTypography(.cardTitle)
                    .foregroundStyle(SemanticColors.textPrimary)
                Text(viewModel.message.senderIdentifier)
                    .moneyverseTypography(.timestamp)
                    .foregroundStyle(SemanticColors.textSecondary)
            }
        }
    }

    private var messageContentCard: some View {
        ElevatedCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(viewModel.message.body)
                    .moneyverseTypography(.bodyPrimary)
                    .foregroundStyle(SemanticColors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Received: \(viewModel.message.receivedTimestampText)")
                    .moneyverseTypography(.timestamp)
                    .foregroundStyle(SemanticColors.textTertiary)
            }
        }
    }

    private func linkInspectionCard(urlText: String) -> some View {
        StandardCard(borderColor: SemanticColors.warning.opacity(0.45)) {
            VStack(alignment: .leading, spacing: 10) {
                CategoryLabel("Inert Link Representation", systemImage: "link", tint: SemanticColors.warning)

                Text(urlText)
                    .moneyverseTypography(.timestamp)
                    .foregroundStyle(SemanticColors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                SecondaryButton("Inspect Link Safely (In-App)", systemImage: "magnifyingglass") {
                    viewModel.isShowingInertLinkInspector = true
                }
            }
        }
    }

    private func paymentRequestCard(amount: Money, reason: String?) -> some View {
        StandardCard(borderColor: SemanticColors.negative.opacity(0.45)) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    CategoryLabel("Simulated Payment Request", systemImage: "indianrupeesign.circle", tint: SemanticColors.negative)
                    Spacer()
                    Text(amount.formatted())
                        .moneyverseTypography(.currencyLineItem)
                        .foregroundStyle(SemanticColors.negative)
                }

                if let reason {
                    Text(reason)
                        .moneyverseTypography(.bodySecondary)
                        .foregroundStyle(SemanticColors.textSecondary)
                }
            }
        }
    }

    private var evidencePanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                "Evidence Investigation",
                eyebrow: "\(viewModel.inspectedCount)/\(viewModel.message.evidence.count) Inspected • \(viewModel.collectedCount) Collected"
            )

            ForEach(viewModel.message.evidence) { item in
                evidenceItemCard(item)
            }
        }
    }

    private func evidenceItemCard(_ item: EvidenceItem) -> some View {
        let inspected = viewModel.isInspected(item)
        let collected = viewModel.isCollected(item)
        let isExpanded = viewModel.expandedEvidenceID == item.id

        return StandardCard(
            padding: 14,
            borderColor: collected ? SemanticColors.accent : SemanticColors.border
        ) {
            VStack(alignment: .leading, spacing: 10) {
                Button {
                    viewModel.inspectEvidence(item)
                } label: {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: item.category.systemImage)
                            .font(.headline)
                            .foregroundStyle(inspected ? SemanticColors.accent : SemanticColors.textSecondary)
                            .accessibilityHidden(true)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.displayTitle)
                                .moneyverseTypography(.cardTitle)
                                .foregroundStyle(SemanticColors.textPrimary)
                                .multilineTextAlignment(.leading)

                            Text(item.displayValue)
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textSecondary)
                                .multilineTextAlignment(.leading)
                        }

                        Spacer()

                        StatusBadge(
                            collected ? "Collected" : (inspected ? "Inspected" : "Tap to Inspect"),
                            tone: collected ? .positive : (inspected ? .informational : .neutral)
                        )
                    }
                    .accessibleTapTarget()
                }
                .buttonStyle(.plain)

                if isExpanded {
                    Divider().overlay(SemanticColors.divider)

                    Text(item.explanation)
                        .moneyverseTypography(.bodySecondary)
                        .foregroundStyle(SemanticColors.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)

                    Text("Check: \(item.whatToCheck)")
                        .moneyverseTypography(.caption)
                        .foregroundStyle(SemanticColors.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)

                    SecondaryButton(
                        collected ? "Remove from Evidence" : "Collect Evidence",
                        systemImage: collected ? "checkmark.circle.fill" : "plus.circle"
                    ) {
                        viewModel.toggleCollectEvidence(item)
                    }
                }
            }
        }
    }

    private var inertLinkSheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                InformationBadge("Safe In-App Link Inspector")

                Text(viewModel.message.inertURLDisplay ?? "")
                    .moneyverseTypography(.sectionHeading)
                    .foregroundStyle(SemanticColors.textPrimary)

                InformationCard(
                    title: "Why This Link Never Opens",
                    message: "MONEYVERSE keeps all URLs inert. Look closely at the protocol (http vs https), unfamiliar domain names, and brand mismatches before trusting any link.",
                    systemImage: "hand.raised.shield.fill"
                )

                Spacer()

                PrimaryButton("Close Inspector") {
                    viewModel.isShowingInertLinkInspector = false
                }
            }
            .padding(24)
            .moneyverseBackground(.dashboard)
            .navigationTitle("Link Inspection")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
        }
    }
}

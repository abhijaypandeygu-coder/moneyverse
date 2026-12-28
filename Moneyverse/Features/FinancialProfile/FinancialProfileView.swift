import SwiftUI

/// Displays the user's simulated financial identity, starting balance, statistics,
/// and milestones while reinforcing that this is an educational simulation.
public struct FinancialProfileView: View {
    @Bindable private var store: FinancialSimulationStore
    @State private var editedName: String = ""
    @State private var isEditingName = false

    public init(store: FinancialSimulationStore) {
        self.store = store
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                identityCard
                simulationStatisticsCard
                milestonesSection

                InformationCard(
                    title: "Educational Simulation Identity",
                    message: "This profile represents a fictional financial simulation. No real bank accounts or real-world transactions are connected.",
                    systemImage: "shield.checkmark.fill",
                    badgeText: "Offline"
                )
            }
            .padding(24)
            .frame(maxWidth: 820)
            .frame(maxWidth: .infinity)
        }
        .moneyverseBackground(.dashboard)
        .navigationTitle("Financial Profile")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .onAppear {
            editedName = store.profile.displayName
        }
    }

    private var identityCard: some View {
        ElevatedCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(SemanticColors.backgroundSecondary)
                            .frame(width: 58, height: 58)
                            .overlay(Circle().stroke(SemanticColors.accent, lineWidth: 1.5))

                        Image(systemName: store.profile.avatarSystemImage)
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(SemanticColors.accent)
                            .accessibilityHidden(true)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("LEVEL \(store.profile.simulationLevel) • \(store.profile.journeyStatus.rawValue.uppercased())")
                            .moneyverseTypography(.metadataLabel)
                            .foregroundStyle(SemanticColors.accent)

                        Text(store.profile.displayName)
                            .moneyverseTypography(.screenHeading)
                            .foregroundStyle(SemanticColors.textPrimary)

                        Text("Profile ID: \(store.profile.profileID.uuidString.prefix(8))")
                            .moneyverseTypography(.timestamp)
                            .foregroundStyle(SemanticColors.textSecondary)
                    }

                    Spacer()
                }

                if isEditingName {
                    HStack(spacing: 10) {
                        TextField("Explorer name", text: $editedName)
                            .textFieldStyle(.roundedBorder)

                        SecondaryButton("Save") {
                            store.updateDisplayName(editedName)
                            isEditingName = false
                        }
                    }
                } else {
                    TertiaryButton("Rename Explorer", systemImage: "pencil") {
                        editedName = store.profile.displayName
                        isEditingName = true
                    }
                }
            }
        }
    }

    private var simulationStatisticsCard: some View {
        StandardCard {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader("Simulation Summary", eyebrow: "Current State")

                AccessibleFinancialRow(
                    title: "Starting Balance",
                    value: store.configuration.initialAvailableCash.formatted()
                )
                Divider().overlay(SemanticColors.divider)
                AccessibleFinancialRow(
                    title: "Available Cash",
                    value: store.summary.availableCash.formatted()
                )
                Divider().overlay(SemanticColors.divider)
                AccessibleFinancialRow(
                    title: "Net Worth",
                    value: store.summary.netWorth.formatted()
                )
                Divider().overlay(SemanticColors.divider)
                AccessibleFinancialRow(
                    title: "Stability Score",
                    value: "\(store.stability.score)/100 (\(store.stability.category.rawValue))"
                )
                Divider().overlay(SemanticColors.divider)
                AccessibleFinancialRow(
                    title: "Scenarios Completed",
                    value: "\(store.profile.scenarioProgress.scenariosCompleted) of \(store.profile.scenarioProgress.availableScenarios)"
                )
            }
        }
    }

    private var milestonesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                "Financial Milestones",
                eyebrow: "\(store.profile.milestones.filter(\.isCompleted).count)/\(store.profile.milestones.count) Completed"
            )

            ForEach(store.profile.milestones) { milestone in
                StandardCard(padding: 14) {
                    HStack(spacing: 12) {
                        Image(systemName: milestone.isCompleted ? "checkmark.seal.fill" : "seal")
                            .font(.title3)
                            .foregroundStyle(milestone.isCompleted ? SemanticColors.positive : SemanticColors.textTertiary)
                            .accessibilityHidden(true)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(milestone.title)
                                .moneyverseTypography(.cardTitle)
                                .foregroundStyle(SemanticColors.textPrimary)

                            Text(milestone.description)
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textSecondary)
                        }

                        Spacer()
                    }
                }
            }
        }
    }
}

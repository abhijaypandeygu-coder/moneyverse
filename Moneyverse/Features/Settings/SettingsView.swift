import SwiftUI

/// Centralized Settings screen integrating Module 2 Appearance, Accessibility status,
/// simulation reset, full application reset, and About MONEYVERSE.
public struct SettingsView: View {
    @Bindable var coordinator: AppCoordinator
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShowingFullResetConfirmation = false
    @State private var isShowingEditLocalProfile = false
    @State private var isShowingLanguagePicker = false

    public init(coordinator: AppCoordinator) {
        self.coordinator = coordinator
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                localProfileSection
                languageSection
                appearanceSection
                soundAndHapticsSection
                accessibilitySection
                dataAndRecoverySection
                simulationControlsSection
                aboutSection
            }
            .padding(24)
            .frame(maxWidth: 820)
            .frame(maxWidth: .infinity)
        }
        .moneyverseBackground(.dashboard)
        .navigationTitle(coordinator.dependencies.languageManager.copy.settingsTitle)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .confirmationDialog(
            "Reset MONEYVERSE?",
            isPresented: $isShowingFullResetConfirmation,
            titleVisibility: .visible
        ) {
            Button("Reset Onboarding & Simulation", role: .destructive) {
                coordinator.performFullApplicationReset()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This clears your onboarding completion, simulation session, and financial profile, returning to the Welcome screen.")
        }
        .sheet(isPresented: $isShowingEditLocalProfile) {
            JourneyIntroCardView(
                existingIdentity: coordinator.localIdentity,
                isModalEdit: true,
                soundManager: coordinator.dependencies.soundManager,
                languageManager: coordinator.dependencies.languageManager
            ) { identity in
                coordinator.saveLocalIdentity(identity)
            }
        }
        .sheet(isPresented: $isShowingLanguagePicker) {
            LanguagePickerSheet(languageManager: coordinator.dependencies.languageManager)
        }
    }

    private var languageSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Language / भाषा", eyebrow: "22 Indian Constitutional Languages")

            StandardCard {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(coordinator.dependencies.languageManager.selectedLanguage.nativeName)
                            .moneyverseTypography(.cardTitle)
                            .foregroundStyle(SemanticColors.textPrimary)
                        Text(coordinator.dependencies.languageManager.selectedLanguage.englishName)
                            .moneyverseTypography(.caption)
                            .foregroundStyle(SemanticColors.textSecondary)
                    }
                    Spacer()
                    SecondaryButton(coordinator.dependencies.languageManager.copy.changeButton, systemImage: "globe") {
                        isShowingLanguagePicker = true
                    }
                    .frame(maxWidth: 140)
                }
            }
        }
    }

    private var localProfileSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(coordinator.dependencies.languageManager.copy.myLocalProfile, eyebrow: "Private On-Device")

            StandardCard {
                VStack(alignment: .leading, spacing: 10) {
                    if let identity = coordinator.localIdentity {
                        HStack(spacing: 12) {
                            Image(systemName: identity.avatarSymbol)
                                .font(.title2.weight(.semibold))
                                .foregroundStyle(SemanticColors.accent)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(identity.displayName)
                                    .moneyverseTypography(.cardTitle)
                                    .foregroundStyle(SemanticColors.textPrimary)
                                Text("\(identity.jobRole) · \(identity.ageGroup)")
                                    .moneyverseTypography(.bodySecondary)
                                    .foregroundStyle(SemanticColors.textSecondary)
                            }
                            Spacer()
                            SuccessBadge("On Device")
                        }
                        Text("Goal: \(identity.primaryGoal)")
                            .moneyverseTypography(.caption)
                            .foregroundStyle(SemanticColors.textSecondary)
                    } else {
                        Text("No local profile saved yet on this device.")
                            .moneyverseTypography(.bodySecondary)
                            .foregroundStyle(SemanticColors.textSecondary)
                    }

                    SecondaryButton(
                        coordinator.localIdentity == nil ? "Set Up Local Profile" : "Edit Local Profile",
                        systemImage: "person.crop.circle.badge.plus"
                    ) {
                        isShowingEditLocalProfile = true
                    }
                }
            }
        }
    }

    private var appearanceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(coordinator.dependencies.languageManager.copy.appearanceTitle, eyebrow: "Module 2 Theme System")

            StandardCard {
                VStack(alignment: .leading, spacing: 12) {
                    Picker("Theme Mode", selection: Bindable(coordinator.dependencies.appearanceManager).themeMode) {
                        ForEach(ThemeMode.allCases) { mode in
                            Label(mode.displayName, systemImage: mode.systemImage)
                                .tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text("Your selected appearance is saved automatically across launches.")
                        .moneyverseTypography(.caption)
                        .foregroundStyle(SemanticColors.textSecondary)
                }
            }
        }
    }

    private var soundAndHapticsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(coordinator.dependencies.languageManager.copy.soundAndHapticsTitle, eyebrow: "Interactive Feedback")

            StandardCard {
                VStack(alignment: .leading, spacing: 14) {
                    Toggle(
                        "Sound Effects",
                        isOn: Bindable(coordinator.dependencies.soundManager).isSoundEnabled
                    )
                    .font(FontStyles.bodyPrimary)
                    .tint(SemanticColors.accent)

                    Divider().overlay(SemanticColors.divider)

                    Toggle(
                        "Haptic Feedback",
                        isOn: Bindable(coordinator.dependencies.soundManager).isHapticsEnabled
                    )
                    .font(FontStyles.bodyPrimary)
                    .tint(SemanticColors.accent)

                    SecondaryButton("Preview Chime", systemImage: "speaker.wave.2.fill") {
                        coordinator.dependencies.soundManager.play(.levelComplete)
                    }
                }
            }
        }
    }

    private var accessibilitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Accessibility", eyebrow: "System Preferences")

            StandardCard {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Reduce Motion")
                            .moneyverseTypography(.bodyPrimary)
                            .foregroundStyle(SemanticColors.textPrimary)
                        Spacer()
                        StatusBadge(
                            reduceMotion ? "Enabled" : "Off",
                            tone: reduceMotion ? .informational : .neutral
                        )
                    }

                    Text("MONEYVERSE automatically adapts animations, Dynamic Type scaling, and VoiceOver descriptions to your iOS Settings.")
                        .moneyverseTypography(.bodySecondary)
                        .foregroundStyle(SemanticColors.textSecondary)
                }
            }
        }
    }

    private var dataAndRecoverySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Data & Recovery", eyebrow: "Module 13 Persistence")

            StandardCard {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Storage Status")
                            .moneyverseTypography(.bodyPrimary)
                            .foregroundStyle(SemanticColors.textPrimary)
                        Spacer()
                        StatusBadge(
                            coordinator.lastRecoveryLevel.rawValue,
                            tone: coordinator.lastRecoveryLevel == .normal ? .positive : .informational
                        )
                    }

                    Text(coordinator.lastRecoveryMessage)
                        .moneyverseTypography(.bodySecondary)
                        .foregroundStyle(SemanticColors.textSecondary)

                    if let savedAt = coordinator.lastPersistedAt {
                        Text("Last saved: \(savedAt.formatted(date: .abbreviated, time: .shortened))")
                            .moneyverseTypography(.caption)
                            .foregroundStyle(SemanticColors.textTertiary)
                    }

                    SecondaryButton("Save Checkpoint Now", systemImage: "externaldrive.badge.checkmark") {
                        Task {
                            await coordinator.persistSimulationCheckpoint(saveAsCheckpoint: true)
                        }
                    }
                }
            }
        }
    }

    private var simulationControlsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Simulation Lifecycle", eyebrow: "Session & Profile")

            StandardCard {
                VStack(spacing: 12) {
                    SecondaryButton("Restart Simulation", systemImage: "arrow.clockwise") {
                        coordinator.restartSimulation()
                    }

                    DestructiveButton("Full Application Reset") {
                        isShowingFullResetConfirmation = true
                    }
                }
            }
        }
    }

    private var aboutSection: some View {
        InformationCard(
            title: "About MONEYVERSE",
            message: "Every choice has a cost. MONEYVERSE is an offline-first educational financial simulator built for the Apple Swift Student Challenge 2027.",
            systemImage: "globe",
            badgeText: "v1.0"
        )
    }
}

import SwiftUI

/// Centralized Settings screen integrating Module 2 Appearance, Accessibility status,
/// simulation reset, full application reset, and About MONEYVERSE.
public struct SettingsView: View {
    @Bindable var coordinator: AppCoordinator
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShowingFullResetConfirmation = false

    public init(coordinator: AppCoordinator) {
        self.coordinator = coordinator
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                appearanceSection
                soundAndHapticsSection
                accessibilitySection
                simulationControlsSection
                aboutSection
            }
            .padding(24)
            .frame(maxWidth: 820)
            .frame(maxWidth: .infinity)
        }
        .moneyverseBackground(.dashboard)
        .navigationTitle("Settings")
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
    }

    private var appearanceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Appearance", eyebrow: "Module 2 Theme System")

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
            SectionHeader("Sound & Haptics", eyebrow: "Interactive Feedback")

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

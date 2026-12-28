import SwiftUI

/// Future MONEYVERSE Dashboard integration placeholder.
///
/// Uses Module 2 Design System components (`WorldNavigationCard`, `SectionHeader`,
/// `StatusBadge`, `AdaptiveBackground`, `NavigationActionButton`) and provides
/// direct access to the Design System Preview Lab.
public struct DashboardPlaceholderView: View {
    @Bindable var coordinator: AppCoordinator
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.colorScheme) private var colorScheme
    @State private var isShowingFullResetConfirmation = false

    private let worldRoutes: [AppRoute] = [
        .worldSurvive,
        .worldDetect,
        .worldGrow,
        .worldRipple
    ]

    public init(coordinator: AppCoordinator) {
        self.coordinator = coordinator
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 28) {
                headerSection
                sessionStatusCard
                worldsSection
                lifecycleControlsSection
            }
            .padding(24)
            .frame(maxWidth: 960)
            .frame(maxWidth: .infinity)
        }
        .moneyverseBackground(.dashboard)
        .navigationTitle("MONEYVERSE")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.large)
        #endif
        .toolbar {
            ToolbarItem(placement: .automatic) {
                NavigationActionButton(
                    colorScheme == .dark ? "Light" : "Dark",
                    systemImage: colorScheme == .dark ? "sun.max.fill" : "moon.fill"
                ) {
                    let target: ThemeMode = colorScheme == .dark ? .light : .dark
                    coordinator.dependencies.appearanceManager.setThemeMode(target)
                }
            }
        }
        .confirmationDialog(
            "Reset MONEYVERSE?",
            isPresented: $isShowingFullResetConfirmation,
            titleVisibility: .visible
        ) {
            Button("Reset Onboarding & Session", role: .destructive) {
                coordinator.performFullApplicationReset()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This clears your onboarding completion and current simulation session, returning to the Welcome screen.")
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            CategoryLabel("Module 1 & 2 Foundation", systemImage: "sparkles")

            Text("Dashboard Placeholder")
                .moneyverseTypography(.welcomeHeadline)
                .foregroundStyle(SemanticColors.textPrimary)
                .accessibilityAddTraits(.isHeader)

            Text("This is the centralized hub for MONEYVERSE. Future modules will replace this placeholder with the live financial overview and world progression.")
                .moneyverseTypography(.bodyPrimary)
                .foregroundStyle(SemanticColors.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var sessionStatusCard: some View {
        ElevatedCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Simulation Session")
                        .moneyverseTypography(.sectionHeading)
                        .foregroundStyle(SemanticColors.textPrimary)

                    Spacer()

                    statusBadge
                }

                if let session = coordinator.sessionManager.currentSession {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Session ID: \(session.sessionID.uuidString.prefix(8))")
                            .moneyverseTypography(.timestamp)
                            .foregroundStyle(SemanticColors.textSecondary)

                        Text("Current Stage: \(session.currentStage.rawValue)")
                            .moneyverseTypography(.bodySecondary)
                            .foregroundStyle(SemanticColors.textSecondary)
                    }
                } else {
                    Text("No active simulation session. Start or restart a session below.")
                        .moneyverseTypography(.bodySecondary)
                        .foregroundStyle(SemanticColors.textSecondary)
                }
            }
        }
    }

    @ViewBuilder
    private var statusBadge: some View {
        switch coordinator.sessionManager.status {
        case .notStarted:
            StatusBadge("Not Started", tone: .neutral)
        case .active:
            SuccessBadge("Active")
        case .completed:
            StatusBadge("Completed", tone: .warning)
        }
    }

    private var worldsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader("World Integration Points", eyebrow: "4 Interconnected Worlds")

            LazyVGrid(columns: gridColumns, spacing: 16) {
                ForEach(worldRoutes) { route in
                    WorldNavigationCard(route: route) {
                        coordinator.openRoute(route)
                    }
                }
            }
        }
    }

    private var lifecycleControlsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader("Session Controls", eyebrow: "Lifecycle")

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    SecondaryButton("Restart Session", systemImage: "arrow.clockwise") {
                        coordinator.restartSimulation()
                    }

                    SecondaryButton("Reset Session", systemImage: "stop.circle") {
                        coordinator.resetSimulation()
                    }

                    SecondaryButton("Full App Reset", systemImage: "trash", isDestructive: true) {
                        isShowingFullResetConfirmation = true
                    }
                }

                VStack(spacing: 10) {
                    SecondaryButton("Restart Session", systemImage: "arrow.clockwise") {
                        coordinator.restartSimulation()
                    }
                    SecondaryButton("Reset Session", systemImage: "stop.circle") {
                        coordinator.resetSimulation()
                    }
                    DestructiveButton("Full App Reset") {
                        isShowingFullResetConfirmation = true
                    }
                }
            }
        }
    }

    private var gridColumns: [GridItem] {
        if horizontalSizeClass == .regular {
            return [
                GridItem(.flexible(), spacing: 16),
                GridItem(.flexible(), spacing: 16)
            ]
        }
        return [GridItem(.flexible())]
    }
}

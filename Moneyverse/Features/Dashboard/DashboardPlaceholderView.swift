import SwiftUI

/// Future MONEYVERSE Dashboard integration placeholder.
///
/// Surfaces the four world integration entry points and active simulation session
/// controls without inventing unimplemented financial calculations.
public struct DashboardPlaceholderView: View {
    @Bindable var coordinator: AppCoordinator
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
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
        .background(AppColors.primaryBackground.ignoresSafeArea())
        .navigationTitle("MONEYVERSE")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.large)
        #endif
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
            Text("MODULE 1 FOUNDATION")
                .moneyverseMetadataStyle()
                .foregroundStyle(AppColors.accentGold)

            Text("Dashboard Placeholder")
                .font(AppTypography.editorialTitle)
                .foregroundStyle(AppColors.primaryText)
                .accessibilityAddTraits(.isHeader)

            Text("This is the centralized hub for MONEYVERSE. Future modules will replace this placeholder with the live financial overview and world progression.")
                .font(AppTypography.bodyMedium)
                .foregroundStyle(AppColors.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var sessionStatusCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Simulation Session")
                    .font(AppTypography.sectionHeading)
                    .foregroundStyle(AppColors.primaryText)

                Spacer()

                statusBadge
            }

            if let session = coordinator.sessionManager.currentSession {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Session ID: \(session.sessionID.uuidString.prefix(8))")
                        .font(AppTypography.bodyRegular)
                        .foregroundStyle(AppColors.secondaryText)

                    Text("Current Stage: \(session.currentStage.rawValue)")
                        .font(AppTypography.bodyRegular)
                        .foregroundStyle(AppColors.secondaryText)
                }
            } else {
                Text("No active simulation session. Start or restart a session below.")
                    .font(AppTypography.bodyRegular)
                    .foregroundStyle(AppColors.secondaryText)
            }
        }
        .padding(20)
        .background(AppColors.secondarySurface)
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AppColors.borderSubtle, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var statusBadge: some View {
        let status = coordinator.sessionManager.status
        let label: String
        let tint: Color

        switch status {
        case .notStarted:
            label = "Not Started"
            tint = AppColors.secondaryText
        case .active:
            label = "Active"
            tint = AppColors.positiveGreen
        case .completed:
            label = "Completed"
            tint = AppColors.accentGold
        }

        return Text(label)
            .font(.caption.weight(.semibold))
            .foregroundStyle(tint)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(tint.opacity(0.14))
            .clipShape(Capsule())
            .accessibilityLabel("Session status: \(label)")
    }

    private var worldsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("World Integration Points")
                .font(AppTypography.sectionHeading)
                .foregroundStyle(AppColors.primaryText)
                .accessibilityAddTraits(.isHeader)

            LazyVGrid(columns: gridColumns, spacing: 16) {
                ForEach(worldRoutes) { route in
                    Button {
                        coordinator.openRoute(route)
                    } label: {
                        worldCard(for: route)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(route.title): \(route.subtitle)")
                    .accessibilityHint("Opens integration placeholder.")
                }
            }
        }
    }

    private func worldCard(for route: AppRoute) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: route.systemImage)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(AppColors.accentGold)
                    .accessibilityHidden(true)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppColors.secondaryText)
                    .accessibilityHidden(true)
            }

            Text(route.title)
                .font(AppTypography.sectionHeading)
                .foregroundStyle(AppColors.primaryText)

            Text(route.subtitle)
                .font(AppTypography.bodyRegular)
                .foregroundStyle(AppColors.secondaryText)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            Text("Integration Placeholder")
                .moneyverseMetadataStyle()
                .foregroundStyle(AppColors.secondaryText)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.secondarySurface)
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AppColors.borderSubtle, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var lifecycleControlsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Session Controls")
                .font(AppTypography.sectionHeading)
                .foregroundStyle(AppColors.primaryText)
                .accessibilityAddTraits(.isHeader)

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
            .frame(maxWidth: .infinity, alignment: .leading)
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

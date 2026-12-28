import SwiftUI

/// Top header displaying the simulated financial identity, journey status,
/// and quick entry points to Profile and Settings.
public struct DashboardHeaderView: View {
    private let profile: FinancialProfile
    private let onOpenProfile: () -> Void
    private let onOpenSettings: () -> Void

    public init(
        profile: FinancialProfile,
        onOpenProfile: @escaping () -> Void,
        onOpenSettings: @escaping () -> Void
    ) {
        self.profile = profile
        self.onOpenProfile = onOpenProfile
        self.onOpenSettings = onOpenSettings
    }

    public var body: some View {
        HStack(alignment: .center, spacing: 14) {
            Button(action: onOpenProfile) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(SemanticColors.surfaceElevated)
                            .frame(width: 46, height: 46)
                            .overlay(Circle().stroke(SemanticColors.accent.opacity(0.6), lineWidth: 1.4))

                        Image(systemName: profile.avatarSystemImage)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(SemanticColors.accent)
                            .accessibilityHidden(true)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("SIMULATED PROFILE • LVL \(profile.simulationLevel)")
                            .moneyverseTypography(.metadataLabel)
                            .foregroundStyle(SemanticColors.accent)

                        Text(profile.displayName)
                            .moneyverseTypography(.sectionHeading)
                            .foregroundStyle(SemanticColors.textPrimary)
                    }
                }
                .accessibleTapTarget()
            }
            .buttonStyle(PressFeedbackButtonStyle())
            .accessibilityLabel("\(profile.displayName), Level \(profile.simulationLevel)")
            .accessibilityHint("Opens your simulated financial profile.")

            Spacer(minLength: 8)

            IconButton(
                systemImage: "gearshape.fill",
                accessibilityLabel: "Settings",
                action: onOpenSettings
            )
        }
    }
}

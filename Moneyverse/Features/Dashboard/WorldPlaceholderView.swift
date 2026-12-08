import SwiftUI

/// Clean integration placeholder for each of the four future MONEYVERSE worlds.
public struct WorldPlaceholderView: View {
    let route: AppRoute
    let onReturnToDashboard: () -> Void

    public init(route: AppRoute, onReturnToDashboard: @escaping () -> Void) {
        self.route = route
        self.onReturnToDashboard = onReturnToDashboard
    }

    public var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: route.systemImage)
                .font(.system(size: 48, weight: .light))
                .foregroundStyle(AppColors.accentGold)
                .accessibilityHidden(true)

            VStack(spacing: 10) {
                Text("FUTURE MODULE INTEGRATION")
                    .moneyverseMetadataStyle()
                    .foregroundStyle(AppColors.accentGold)

                Text(route.title)
                    .font(AppTypography.editorialTitle)
                    .foregroundStyle(AppColors.primaryText)
                    .accessibilityAddTraits(.isHeader)

                Text(route.subtitle)
                    .font(AppTypography.bodyMedium)
                    .foregroundStyle(AppColors.secondaryText)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 460)
            }

            PrimaryButton("Return to Dashboard", systemImage: "arrow.uturn.backward") {
                onReturnToDashboard()
            }
            .frame(maxWidth: 280)

            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.primaryBackground.ignoresSafeArea())
        .navigationTitle(route.title)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}

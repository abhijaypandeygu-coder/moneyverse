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
                .foregroundStyle(SemanticColors.accent)
                .accessibilityHidden(true)

            VStack(spacing: 10) {
                CategoryLabel("Future Module Integration", systemImage: "sparkles")

                Text(route.title)
                    .moneyverseTypography(.worldHeadline)
                    .foregroundStyle(SemanticColors.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                Text(route.subtitle)
                    .moneyverseTypography(.bodyPrimary)
                    .foregroundStyle(SemanticColors.textSecondary)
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
        .moneyverseBackground(.worldIntroduction)
        .navigationTitle(route.title)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}

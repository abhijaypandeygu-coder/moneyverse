import SwiftUI

/// Restrained radial gradient backdrop for the Welcome screen.
struct WelcomeOrbitalBackdrop: View {
    var body: some View {
        ZStack {
            AppColors.backgroundNavy
                .ignoresSafeArea()

            RadialGradient(
                colors: [
                    AppColors.accentGold.opacity(0.12),
                    AppColors.backgroundNavy.opacity(0.0)
                ],
                center: .center,
                startRadius: 20,
                endRadius: 420
            )
            .ignoresSafeArea()
        }
        .accessibilityHidden(true)
    }
}

import SwiftUI

/// Renders a single onboarding page with accessible typography, illustration,
/// and optional simulation disclaimer card on the final page.
struct OnboardingPageView: View {
    let page: OnboardingPage
    @Binding var isDisclaimerAcknowledged: Bool

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                OnboardingIllustrationView(kind: page.illustration)

                VStack(alignment: .leading, spacing: 10) {
                    Text(page.eyebrow)
                        .moneyverseMetadataStyle()
                        .foregroundStyle(AppColors.accentGold)

                    Text(page.title)
                        .font(AppTypography.editorialTitle)
                        .foregroundStyle(AppColors.primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)

                    Text(page.description)
                        .font(AppTypography.bodyMedium)
                        .foregroundStyle(AppColors.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if page.requiresDisclaimerAcknowledgement {
                    DisclaimerCard(isAcknowledged: $isDisclaimerAcknowledged)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .frame(maxWidth: 640)
            .frame(maxWidth: .infinity)
        }
    }
}

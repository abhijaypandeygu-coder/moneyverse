import SwiftUI

/// Three-page horizontal onboarding flow with persistent progress and required disclaimer.
public struct OnboardingView: View {
    @State private var viewModel: OnboardingViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(viewModel: OnboardingViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        VStack(spacing: 0) {
            headerBar

            TabView(selection: pageSelectionBinding) {
                ForEach(viewModel.pages) { page in
                    OnboardingPageView(
                        page: page,
                        isDisclaimerAcknowledged: $viewModel.isDisclaimerAcknowledged
                    )
                    .tag(page.id)
                }
            }
            #if os(iOS)
            .tabViewStyle(.page(indexDisplayMode: .never))
            #endif

            footerControls
        }
        .background(AppColors.primaryBackground.ignoresSafeArea())
    }

    private var headerBar: some View {
        HStack {
            Text("MONEYVERSE")
                .moneyverseMetadataStyle()
                .foregroundStyle(AppColors.secondaryText)

            Spacer()

            if viewModel.canSkip {
                Button("Skip") {
                    withAnimation(
                        AppAnimations.respectingReduceMotion(
                            AppAnimations.interactiveSpring,
                            reduceMotion: reduceMotion
                        )
                    ) {
                        viewModel.skipToFinalPage()
                    }
                }
                .font(AppTypography.bodyMedium)
                .foregroundStyle(AppColors.primaryText)
                .frame(minWidth: 44, minHeight: 44)
                .accessibilityLabel("Skip to final onboarding step")
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 4)
        .frame(maxWidth: 688)
    }

    private var footerControls: some View {
        VStack(spacing: 18) {
            PageIndicator(
                totalPages: viewModel.pages.count,
                currentPage: viewModel.currentPageIndex
            )

            HStack(spacing: 12) {
                if !viewModel.isFirstPage {
                    SecondaryButton("Back", systemImage: "chevron.left") {
                        withAnimation(
                            AppAnimations.respectingReduceMotion(
                                AppAnimations.interactiveSpring,
                                reduceMotion: reduceMotion
                            )
                        ) {
                            viewModel.goBack()
                        }
                    }
                }

                if viewModel.isLastPage {
                    PrimaryButton(
                        "Start My Journey",
                        systemImage: "arrow.right",
                        style: .navyAdaptive,
                        isEnabled: viewModel.canStartJourney
                    ) {
                        viewModel.startJourney()
                    }
                    .accessibilityHint(
                        viewModel.canStartJourney
                        ? "Enters the MONEYVERSE dashboard."
                        : "Acknowledge the simulation disclaimer above to continue."
                    )
                } else {
                    PrimaryButton(
                        "Next",
                        systemImage: "arrow.right",
                        style: .navyAdaptive
                    ) {
                        withAnimation(
                            AppAnimations.respectingReduceMotion(
                                AppAnimations.interactiveSpring,
                                reduceMotion: reduceMotion
                            )
                        ) {
                            viewModel.goNext()
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 24)
        .frame(maxWidth: 688)
    }

    private var pageSelectionBinding: Binding<Int> {
        Binding(
            get: { viewModel.currentPageIndex },
            set: { newValue in
                withAnimation(
                    AppAnimations.respectingReduceMotion(
                        AppAnimations.interactiveSpring,
                        reduceMotion: reduceMotion
                    )
                ) {
                    viewModel.currentPageIndex = newValue
                }
            }
        )
    }
}

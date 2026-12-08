import SwiftUI

/// Premium, cinematic Welcome screen for first-time MONEYVERSE users.
public struct WelcomeView: View {
    private enum Layout {
        static let maxContentWidth: CGFloat = 540
        static let compactOrbitalSize: CGFloat = 156
        static let regularOrbitalSize: CGFloat = 196
    }

    @State private var viewModel: WelcomeViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    public init(viewModel: WelcomeViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        ZStack {
            WelcomeOrbitalBackdrop()

            GeometryReader { geometry in
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 0) {
                        Spacer(minLength: 32)

                        VStack(spacing: 28) {
                            OrbitalLogo(
                                size: orbitalSize,
                                isExpanded: viewModel.areRingsExpanded,
                                isBreathing: viewModel.isBreathing
                            )
                            .opacity(viewModel.isLogoVisible ? 1 : 0)
                            .scaleEffect(viewModel.isLogoVisible ? 1 : 0.92)
                            .animation(
                                AppAnimations.respectingReduceMotion(
                                    .easeOut(duration: AppAnimations.orbitalExpandDuration),
                                    reduceMotion: reduceMotion
                                ),
                                value: viewModel.areRingsExpanded
                            )
                            .animation(
                                AppAnimations.respectingReduceMotion(
                                    AppAnimations.orbitalBreath,
                                    reduceMotion: reduceMotion
                                ),
                                value: viewModel.isBreathing
                            )

                            VStack(spacing: 14) {
                                Text("MONEYVERSE")
                                    .font(AppTypography.brandWordmark)
                                    .tracking(4)
                                    .foregroundStyle(AppColors.onNavyPrimaryText)
                                    .opacity(viewModel.isLogoVisible ? 1 : 0)
                                    .animation(
                                        AppAnimations.respectingReduceMotion(
                                            .easeOut(duration: AppAnimations.logoFadeDuration),
                                            reduceMotion: reduceMotion
                                        ),
                                        value: viewModel.isLogoVisible
                                    )
                                    .accessibilityAddTraits(.isHeader)

                                Text("Every choice has a cost.")
                                    .font(AppTypography.editorialTitle)
                                    .foregroundStyle(AppColors.accentGold)
                                    .multilineTextAlignment(.center)
                                    .opacity(viewModel.isTaglineVisible ? 1 : 0)
                                    .offset(y: viewModel.isTaglineVisible || reduceMotion ? 0 : 10)
                                    .animation(
                                        AppAnimations.respectingReduceMotion(
                                            AppAnimations.editorialEaseOut,
                                            reduceMotion: reduceMotion
                                        ),
                                        value: viewModel.isTaglineVisible
                                    )

                                Text("Explore the decisions that shape your financial future.")
                                    .font(AppTypography.bodyMedium)
                                    .foregroundStyle(AppColors.onNavySecondaryText)
                                    .multilineTextAlignment(.center)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .opacity(viewModel.isTaglineVisible ? 1 : 0)
                                    .animation(
                                        AppAnimations.respectingReduceMotion(
                                            AppAnimations.editorialEaseOut,
                                            reduceMotion: reduceMotion
                                        ),
                                        value: viewModel.isTaglineVisible
                                    )
                            }

                            VStack(spacing: 16) {
                                PrimaryButton(
                                    "Enter Your Universe",
                                    systemImage: "arrow.right",
                                    style: .goldOnDark
                                ) {
                                    viewModel.enterUniverse()
                                }
                                .frame(maxWidth: 340)

                                Text("An interactive financial learning experience.")
                                    .font(AppTypography.bodyRegular)
                                    .foregroundStyle(AppColors.onNavySecondaryText.opacity(0.85))
                                    .multilineTextAlignment(.center)
                            }
                            .opacity(viewModel.isCTAVisible ? 1 : 0)
                            .offset(y: viewModel.isCTAVisible || reduceMotion ? 0 : 12)
                            .animation(
                                AppAnimations.respectingReduceMotion(
                                    AppAnimations.editorialEaseOut,
                                    reduceMotion: reduceMotion
                                ),
                                value: viewModel.isCTAVisible
                            )
                        }
                        .frame(maxWidth: Layout.maxContentWidth)
                        .padding(.horizontal, 28)

                        Spacer(minLength: 32)
                    }
                    .frame(minHeight: geometry.size.height)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .task {
            await viewModel.startEntrance(reduceMotion: reduceMotion)
        }
    }

    private var orbitalSize: CGFloat {
        horizontalSizeClass == .regular ? Layout.regularOrbitalSize : Layout.compactOrbitalSize
    }
}

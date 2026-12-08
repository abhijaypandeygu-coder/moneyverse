import SwiftUI

/// Custom editorial vector illustrations for each onboarding step.
struct OnboardingIllustrationView: View {
    private enum Layout {
        static let cardHeight: CGFloat = 176
        static let cornerRadius: CGFloat = 20
    }

    let kind: OnboardingPage.IllustrationKind

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous)
                .fill(AppColors.secondarySurface)
                .overlay(
                    RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous)
                        .stroke(AppColors.borderSubtle, lineWidth: 1)
                )

            illustrationContent
                .padding(24)
        }
        .frame(height: Layout.cardHeight)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var illustrationContent: some View {
        switch kind {
        case .branchingDecision:
            branchingDecisionIllustration
        case .simulatedWallet:
            simulatedWalletIllustration
        case .threeTimelines:
            threeTimelinesIllustration
        }
    }

    private var branchingDecisionIllustration: some View {
        HStack(spacing: 24) {
            nodeCircle(color: AppColors.accentGold, icon: "person.fill", size: 46)

            Image(systemName: "arrow.triangle.branch")
                .font(.system(size: 30, weight: .medium))
                .foregroundStyle(AppColors.primaryText.opacity(0.65))

            VStack(spacing: 18) {
                HStack(spacing: 10) {
                    nodeCircle(color: AppColors.positiveGreen, icon: "checkmark", size: 34)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(AppColors.positiveGreen.opacity(0.28))
                        .frame(width: 68, height: 10)
                }

                HStack(spacing: 10) {
                    nodeCircle(color: AppColors.riskCoral, icon: "exclamationmark", size: 34)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(AppColors.riskCoral.opacity(0.28))
                        .frame(width: 52, height: 10)
                }
            }
        }
    }

    private var simulatedWalletIllustration: some View {
        HStack(spacing: 20) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(AppColors.backgroundNavy)
                    .frame(width: 112, height: 84)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "wallet.bifold.fill")
                            .foregroundStyle(AppColors.accentGold)
                        Spacer()
                        Text("DEMO")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(AppColors.backgroundNavy)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(AppColors.accentGold)
                            .clipShape(Capsule())
                    }

                    RoundedRectangle(cornerRadius: 3)
                        .fill(AppColors.backgroundIvory.opacity(0.85))
                        .frame(width: 64, height: 8)

                    RoundedRectangle(cornerRadius: 3)
                        .fill(AppColors.backgroundIvory.opacity(0.4))
                        .frame(width: 44, height: 6)
                }
                .padding(12)
                .frame(width: 112, height: 84)
            }

            VStack(alignment: .leading, spacing: 10) {
                pillRow(icon: "lock.open.display", label: "Offline Simulation", color: AppColors.positiveGreen)
                pillRow(icon: "banknote", label: "Fictional Currency", color: AppColors.accentGold)
                pillRow(icon: "hand.raised.slash", label: "Zero Real Risk", color: AppColors.primaryText)
            }
        }
    }

    private var threeTimelinesIllustration: some View {
        VStack(spacing: 14) {
            timelineRow(label: "Path A", fillRatio: 0.92, color: AppColors.positiveGreen)
            timelineRow(label: "Path B", fillRatio: 0.66, color: AppColors.accentGold)
            timelineRow(label: "Path C", fillRatio: 0.42, color: AppColors.riskCoral)
        }
        .frame(maxWidth: 260)
    }

    private func nodeCircle(color: Color, icon: String, size: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(color.opacity(0.18))
                .frame(width: size, height: size)
            Circle()
                .stroke(color, lineWidth: 1.5)
                .frame(width: size, height: size)
            Image(systemName: icon)
                .font(.system(size: size * 0.38, weight: .semibold))
                .foregroundStyle(color)
        }
    }

    private func pillRow(icon: String, label: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption.weight(.semibold))
                .foregroundStyle(color)
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(AppColors.secondaryText)
        }
    }

    private func timelineRow(label: String, fillRatio: CGFloat, color: Color) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(color)
                .frame(width: 10, height: 10)

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(AppColors.borderSubtle)
                    Capsule()
                        .fill(color.opacity(0.85))
                        .frame(width: proxy.size.width * fillRatio)
                }
            }
            .frame(height: 10)

            Text(label)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(AppColors.secondaryText)
                .frame(width: 44, alignment: .trailing)
        }
        .frame(height: 16)
    }
}

import SwiftUI

/// Subtle gold orbital/ripple emblem representing MONEYVERSE's branching financial universe.
public struct OrbitalLogo: View {
    private enum Metrics {
        static let outerRingOpacity: Double = 0.22
        static let middleRingOpacity: Double = 0.42
        static let innerRingOpacity: Double = 0.72
        static let coreDiameterRatio: CGFloat = 0.22
        static let middleDiameterRatio: CGFloat = 0.62
        static let satelliteSize: CGFloat = 7
        static let expandedScale: CGFloat = 1.0
        static let collapsedScale: CGFloat = 0.76
        static let breathingScale: CGFloat = 1.045
    }

    private let size: CGFloat
    private let isExpanded: Bool
    private let isBreathing: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        size: CGFloat = 180,
        isExpanded: Bool = true,
        isBreathing: Bool = false
    ) {
        self.size = size
        self.isExpanded = isExpanded
        self.isBreathing = isBreathing
    }

    public var body: some View {
        ZStack {
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [
                            AppColors.accentGold.opacity(Metrics.outerRingOpacity),
                            AppColors.accentGold.opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.2
                )
                .frame(width: size, height: size)
                .scaleEffect(ringScale)

            Circle()
                .stroke(
                    AppColors.accentGold.opacity(Metrics.middleRingOpacity),
                    style: StrokeStyle(lineWidth: 1.4, dash: [4, 6])
                )
                .frame(width: size * Metrics.middleDiameterRatio, height: size * Metrics.middleDiameterRatio)
                .scaleEffect(isExpanded ? 1.0 : 0.82)

            Circle()
                .stroke(
                    AppColors.accentGold.opacity(Metrics.innerRingOpacity),
                    lineWidth: 1.6
                )
                .frame(width: size * 0.38, height: size * 0.38)

            Circle()
                .fill(AppColors.accentGold)
                .frame(width: size * Metrics.coreDiameterRatio, height: size * Metrics.coreDiameterRatio)
                .shadow(color: AppColors.accentGold.opacity(0.35), radius: 12)

            Circle()
                .fill(AppColors.accentGold)
                .frame(width: Metrics.satelliteSize, height: Metrics.satelliteSize)
                .offset(x: size * Metrics.middleDiameterRatio * 0.5)
                .rotationEffect(.degrees(isExpanded ? -28 : -90))
        }
        .accessibilityHidden(true)
    }

    private var ringScale: CGFloat {
        guard isExpanded else { return Metrics.collapsedScale }
        if !reduceMotion && isBreathing {
            return Metrics.breathingScale
        }
        return Metrics.expandedScale
    }
}

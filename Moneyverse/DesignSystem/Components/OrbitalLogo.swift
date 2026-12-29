import SwiftUI

/// Subtle gold orbital/ripple emblem representing MONEYVERSE's interconnected financial universe.
public struct OrbitalLogo: View {
    private enum Metrics {
        static let outerRingOpacity: Double = 0.24
        static let middleRingOpacity: Double = 0.44
        static let innerRingOpacity: Double = 0.74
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

    @State private var orbitAngle: Double = 0
    @State private var counterOrbitAngle: Double = 0
    @State private var corePulse = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        size: CGFloat = 180,
        isExpanded: Bool = true,
        isBreathing: Bool = true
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
                            BrandColors.gold.opacity(Metrics.outerRingOpacity),
                            BrandColors.gold.opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.2
                )
                .frame(width: size, height: size)
                .scaleEffect(ringScale)
                .rotationEffect(.degrees(reduceMotion ? 0 : orbitAngle))

            Circle()
                .stroke(
                    BrandColors.gold.opacity(Metrics.middleRingOpacity),
                    style: StrokeStyle(lineWidth: 1.4, dash: [4, 6])
                )
                .frame(width: size * Metrics.middleDiameterRatio, height: size * Metrics.middleDiameterRatio)
                .scaleEffect(isExpanded ? 1.0 : 0.82)
                .rotationEffect(.degrees(reduceMotion ? 0 : counterOrbitAngle))

            Circle()
                .stroke(
                    BrandColors.gold.opacity(Metrics.innerRingOpacity),
                    lineWidth: 1.6
                )
                .frame(width: size * 0.38, height: size * 0.38)
                .scaleEffect(reduceMotion ? 1.0 : (corePulse ? 1.06 : 0.96))

            Circle()
                .fill(BrandColors.gold)
                .frame(width: size * Metrics.coreDiameterRatio, height: size * Metrics.coreDiameterRatio)
                .shadow(color: BrandColors.gold.opacity(corePulse ? 0.55 : 0.28), radius: corePulse ? 18 : 10)
                .scaleEffect(reduceMotion ? 1.0 : (corePulse ? 1.08 : 0.96))

            Circle()
                .fill(BrandColors.gold)
                .frame(width: Metrics.satelliteSize, height: Metrics.satelliteSize)
                .shadow(color: BrandColors.gold.opacity(0.7), radius: 5)
                .offset(x: size * Metrics.middleDiameterRatio * 0.5)
                .rotationEffect(.degrees((isExpanded ? -28 : -90) + (reduceMotion ? 0 : orbitAngle)))
        }
        .accessibilityHidden(true)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.linear(duration: 18).repeatForever(autoreverses: false)) {
                orbitAngle = 360
            }
            withAnimation(.linear(duration: 28).repeatForever(autoreverses: false)) {
                counterOrbitAngle = -360
            }
            withAnimation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true)) {
                corePulse = true
            }
        }
    }

    private var ringScale: CGFloat {
        guard isExpanded else { return Metrics.collapsedScale }
        if !reduceMotion && isBreathing {
            return Metrics.breathingScale
        }
        return Metrics.expandedScale
    }
}

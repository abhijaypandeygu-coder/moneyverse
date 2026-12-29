import SwiftUI

// MARK: - Continuous Shimmer Sweep

/// Continuously sweeps a restrained diagonal light sheen across a view.
/// Respects Reduce Motion by rendering no moving overlay.
public struct ContinuousShimmerModifier: ViewModifier {
    let duration: Double
    let opacity: Double
    @State private var phase: CGFloat = -1.2
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public func body(content: Content) -> some View {
        content
            .overlay {
                if !reduceMotion {
                    GeometryReader { proxy in
                        let width = proxy.size.width
                        LinearGradient(
                            stops: [
                                .init(color: .clear, location: 0.0),
                                .init(color: BrandColors.gold.opacity(opacity * 0.4), location: 0.35),
                                .init(color: .white.opacity(opacity), location: 0.5),
                                .init(color: BrandColors.gold.opacity(opacity * 0.4), location: 0.65),
                                .init(color: .clear, location: 1.0)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .frame(width: width * 0.85)
                        .offset(x: phase * width * 1.4)
                        .blendMode(.plusLighter)
                        .allowsHitTesting(false)
                    }
                    .clipped()
                    .allowsHitTesting(false)
                    .onAppear {
                        withAnimation(.linear(duration: duration).repeatForever(autoreverses: false)) {
                            phase = 1.6
                        }
                    }
                }
            }
            .clipped()
    }
}

// MARK: - Continuous Breathing Pulse

/// Gently breathes scale and opacity continuously for focal icons, badges, and chevrons.
public struct ContinuousBreathingModifier: ViewModifier {
    let minScale: CGFloat
    let maxScale: CGFloat
    let duration: Double
    @State private var isExpanded = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public func body(content: Content) -> some View {
        content
            .scaleEffect(reduceMotion ? 1.0 : (isExpanded ? maxScale : minScale))
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                    isExpanded = true
                }
            }
    }
}

// MARK: - Continuous Ambient Float

/// Soft vertical ambient drift mimicking weightless orbital suspension.
public struct ContinuousFloatModifier: ViewModifier {
    let amplitude: CGFloat
    let duration: Double
    @State private var isUp = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public func body(content: Content) -> some View {
        content
            .offset(y: reduceMotion ? 0 : (isUp ? -amplitude : amplitude))
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                    isUp = true
                }
            }
    }
}

// MARK: - Continuous Orbiting Gold Hairline Border

/// Continuously rotates a subtle gold angular gradient along a card's rounded border.
public struct ContinuousOrbitBorderModifier: ViewModifier {
    let cornerRadius: CGFloat
    let duration: Double
    let opacity: Double
    @State private var angle: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public func body(content: Content) -> some View {
        content
            .overlay {
                if !reduceMotion {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(
                            AngularGradient(
                                gradient: Gradient(colors: [
                                    BrandColors.gold.opacity(0.05),
                                    BrandColors.gold.opacity(opacity),
                                    BrandColors.secondaryGold.opacity(opacity * 0.6),
                                    BrandColors.gold.opacity(0.04),
                                    BrandColors.gold.opacity(0.05)
                                ]),
                                center: .center,
                                angle: .degrees(angle)
                            ),
                            lineWidth: 1.25
                        )
                        .allowsHitTesting(false)
                        .onAppear {
                            withAnimation(.linear(duration: duration).repeatForever(autoreverses: false)) {
                                angle = 360
                            }
                        }
                }
            }
    }
}

// MARK: - Continuous Ambient Particle & Ripple Background

/// Lightweight Canvas-rendered ambient stardust particles and expanding gold ripple rings.
/// Runs cleanly at 30 fps and pauses entirely when Reduce Motion is enabled.
public struct AmbientParticleFieldView: View {
    private let density: Int
    private let accentColor: Color
    private let showRipples: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        density: Int = 18,
        accentColor: Color = BrandColors.gold,
        showRipples: Bool = true
    ) {
        self.density = max(0, density)
        self.accentColor = accentColor
        self.showRipples = showRipples
    }

    public var body: some View {
        if !reduceMotion {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                Canvas { context, size in
                    if showRipples {
                        let center = CGPoint(x: size.width * 0.5, y: size.height * 0.22)
                        let maxRadius = max(size.width, size.height) * 0.58
                        for ring in 0..<3 {
                            let phase = (t * 0.14 + Double(ring) / 3.0).truncatingRemainder(dividingBy: 1.0)
                            let radius = max(12, CGFloat(phase) * maxRadius)
                            let alpha = sin(phase * .pi) * 0.085
                            let rect = CGRect(
                                x: center.x - radius,
                                y: center.y - radius,
                                width: radius * 2,
                                height: radius * 2
                            )
                            context.stroke(
                                Path(ellipseIn: rect),
                                with: .color(accentColor.opacity(alpha)),
                                lineWidth: 1.0
                            )
                        }
                    }

                    for i in 0..<density {
                        let seed = Double(i) * 1.61803398875
                        let baseX = (sin(seed * 12.9898) * 0.5 + 0.5)
                        let speed = 0.012 + (Double(i % 5) * 0.004)
                        let driftY = 1.0 - (t * speed + seed).truncatingRemainder(dividingBy: 1.0)
                        let swayX = sin(t * 0.45 + seed * 3.1) * 18.0
                        let x = CGFloat(baseX) * size.width + CGFloat(swayX)
                        let y = CGFloat(driftY) * size.height
                        let radius = CGFloat(1.4 + Double(i % 3) * 0.9)
                        let twinkle = 0.06 + (sin(t * 1.6 + seed * 5.0) * 0.5 + 0.5) * 0.14

                        let rect = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
                        context.fill(
                            Path(ellipseIn: rect),
                            with: .color(accentColor.opacity(twinkle))
                        )
                    }
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }
}

// MARK: - View Convenience Extensions

public extension View {
    func moneyverseShimmer(duration: Double = 3.2, opacity: Double = 0.18) -> some View {
        modifier(ContinuousShimmerModifier(duration: duration, opacity: opacity))
    }

    func moneyverseBreathing(minScale: CGFloat = 0.96, maxScale: CGFloat = 1.04, duration: Double = 2.4) -> some View {
        modifier(ContinuousBreathingModifier(minScale: minScale, maxScale: maxScale, duration: duration))
    }

    func moneyverseFloating(amplitude: CGFloat = 4, duration: Double = 3.4) -> some View {
        modifier(ContinuousFloatModifier(amplitude: amplitude, duration: duration))
    }

    func moneyverseOrbitBorder(cornerRadius: CGFloat = AccessibilityConstants.cardCornerRadius, duration: Double = 9.0, opacity: Double = 0.34) -> some View {
        modifier(ContinuousOrbitBorderModifier(cornerRadius: cornerRadius, duration: duration, opacity: opacity))
    }
}

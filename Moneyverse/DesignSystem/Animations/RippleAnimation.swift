import SwiftUI

/// Foundation for MONEYVERSE's signature Ripple Effect visualizations:
/// decision selection, consequence propagation, and timeline comparison.
public struct RippleEffectView: View {
    public enum Style {
        case gold
        case positive
        case risk

        var color: Color {
            switch self {
            case .gold: return BrandColors.gold
            case .positive: return BrandColors.positiveGreen
            case .risk: return BrandColors.riskCoral
            }
        }
    }

    private let trigger: Int
    private let style: Style
    private let ringCount: Int
    private let maxDiameter: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isExpanding = false

    public init(
        trigger: Int,
        style: Style = .gold,
        ringCount: Int = 3,
        maxDiameter: CGFloat = 180
    ) {
        self.trigger = trigger
        self.style = style
        self.ringCount = max(1, ringCount)
        self.maxDiameter = maxDiameter
    }

    public var body: some View {
        ZStack {
            if reduceMotion {
                Circle()
                    .stroke(style.color.opacity(0.45), lineWidth: 2)
                    .frame(width: maxDiameter * 0.65, height: maxDiameter * 0.65)
            } else {
                ForEach(0..<ringCount, id: \.self) { index in
                    let delay = Double(index) * 0.14
                    Circle()
                        .stroke(style.color.opacity(isExpanding ? 0.0 : 0.55), lineWidth: 1.8)
                        .frame(width: maxDiameter, height: maxDiameter)
                        .scaleEffect(isExpanding ? 1.0 : 0.28)
                        .animation(
                            AnimationPresets.rippleExpand.delay(delay),
                            value: isExpanding
                        )
                }
            }
        }
        .onChange(of: trigger) { _, _ in
            guard !reduceMotion else { return }
            isExpanding = false
            Task { @MainActor in
                await Task.yield()
                isExpanding = true
            }
        }
        .accessibilityHidden(true)
    }
}

/// Interactive timeline node indicator used in decision & consequence previews.
public struct RippleTimelinePulse: View {
    private let isActive: Bool
    private let tint: Color

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(isActive: Bool, tint: Color = BrandColors.gold) {
        self.isActive = isActive
        self.tint = tint
    }

    public var body: some View {
        ZStack {
            Circle()
                .fill(tint.opacity(isActive ? 0.22 : 0.08))
                .frame(width: isActive ? 28 : 18, height: isActive ? 28 : 18)

            Circle()
                .fill(tint)
                .frame(width: 10, height: 10)
        }
        .animation(
            MotionManager.animation(AnimationPresets.interactiveSpring, reduceMotion: reduceMotion),
            value: isActive
        )
        .accessibilityHidden(true)
    }
}

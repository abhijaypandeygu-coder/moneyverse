import SwiftUI

/// Interactive sandbox for testing MONEYVERSE's Orbital Logo, Ripple Effect, and Reduce Motion.
public struct AnimationPreviewView: View {
    @State private var rippleTrigger = 0
    @State private var rippleStyle: RippleEffectView.Style = .gold
    @State private var isOrbitalBreathing = true
    @State private var isTimelineActive = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            SectionHeader("Motion & Ripple Lab", eyebrow: "Reduce Motion Aware")

            InformationCard(
                title: "System Reduce Motion",
                message: reduceMotion
                    ? "Reduce Motion is ENABLED. Continuous breathing and large ripple expansions are replaced with static/opacity feedback."
                    : "Reduce Motion is DISABLED. Subtle orbital breathing and ripple expansions are active.",
                systemImage: "figure.walk.motion",
                badgeText: reduceMotion ? "Reduced" : "Full Motion"
            )

            StandardCard {
                VStack(spacing: 18) {
                    Text("Orbital Emblem")
                        .moneyverseTypography(.cardTitle)
                        .foregroundStyle(SemanticColors.textPrimary)

                    ZStack {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(BrandColors.navy)
                            .frame(height: 190)

                        OrbitalLogo(size: 140, isExpanded: true, isBreathing: isOrbitalBreathing)
                            .animation(
                                MotionManager.animation(AnimationPresets.orbitalBreath, reduceMotion: reduceMotion),
                                value: isOrbitalBreathing
                            )
                    }

                    Toggle("Breathing Motion", isOn: $isOrbitalBreathing)
                        .font(FontStyles.bodyPrimary)
                        .tint(SemanticColors.accent)
                }
            }

            StandardCard {
                VStack(spacing: 18) {
                    HStack {
                        Text("Ripple Effect Foundation")
                            .moneyverseTypography(.cardTitle)
                            .foregroundStyle(SemanticColors.textPrimary)

                        Spacer()

                        RippleTimelinePulse(isActive: isTimelineActive)
                    }

                    ZStack {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(SemanticColors.backgroundSecondary)
                            .frame(height: 200)

                        RippleEffectView(trigger: rippleTrigger, style: rippleStyle, ringCount: 3, maxDiameter: 168)

                        Circle()
                            .fill(SemanticColors.accent)
                            .frame(width: 18, height: 18)
                    }

                    HStack(spacing: 10) {
                        SecondaryButton("Gold Ripple") {
                            rippleStyle = .gold
                            rippleTrigger += 1
                            isTimelineActive.toggle()
                        }
                        SecondaryButton("Positive") {
                            rippleStyle = .positive
                            rippleTrigger += 1
                            isTimelineActive.toggle()
                        }
                        SecondaryButton("Risk") {
                            rippleStyle = .risk
                            rippleTrigger += 1
                            isTimelineActive.toggle()
                        }
                    }
                }
            }
        }
    }
}

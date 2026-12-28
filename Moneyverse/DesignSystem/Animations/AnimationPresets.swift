import SwiftUI

/// Reusable SwiftUI animation curves and transitions for MONEYVERSE.
public enum AnimationPresets {
    public static let micro = Animation.easeOut(duration: AnimationTokens.microDuration)
    public static let standard = Animation.easeInOut(duration: AnimationTokens.standardDuration)
    public static let editorialEaseOut = Animation.easeOut(duration: AnimationTokens.editorialDuration)
    public static let interactiveSpring = Animation.spring(
        response: AnimationTokens.springResponse,
        dampingFraction: AnimationTokens.springDamping
    )

    public static let orbitalBreath = Animation.easeInOut(duration: AnimationTokens.orbitalBreathingDuration)
        .repeatForever(autoreverses: true)

    public static let rippleExpand = Animation.easeOut(duration: AnimationTokens.rippleDuration)

    /// Subtle screen entrance transition that collapses to opacity when Reduce Motion is enabled.
    public static func screenTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
        ? .opacity
        : .asymmetric(
            insertion: .opacity.combined(with: .scale(scale: 0.985)),
            removal: .opacity
        )
    }

    /// Subtle card appearance transition.
    public static func cardEntrance(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
        ? .opacity
        : .opacity.combined(with: .move(edge: .bottom))
    }
}

/// Consistent press-scale micro-interaction that respects Reduce Motion.
public struct PressFeedbackButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? AnimationTokens.pressedScale : 1.0)
            .opacity(configuration.isPressed ? 0.90 : 1.0)
            .animation(
                reduceMotion ? nil : AnimationPresets.micro,
                value: configuration.isPressed
            )
    }
}

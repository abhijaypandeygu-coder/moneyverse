import SwiftUI

/// Compatibility facade bridging Module 1 `AppAnimations` references to Module 2
/// `AnimationTokens`, `AnimationPresets`, and `MotionManager`.
public enum AppAnimations {
    public static let logoFadeDuration = AnimationTokens.logoFadeDuration
    public static let orbitalExpandDuration = AnimationTokens.orbitalExpandDuration
    public static let orbitalBreathingDuration = AnimationTokens.orbitalBreathingDuration
    public static let taglineRevealDelay = AnimationTokens.taglineRevealDelay
    public static let ctaRevealDelay = AnimationTokens.ctaRevealDelay

    public static let editorialEaseOut = AnimationPresets.editorialEaseOut
    public static let interactiveSpring = AnimationPresets.interactiveSpring
    public static let orbitalBreath = AnimationPresets.orbitalBreath

    public static func respectingReduceMotion(
        _ animation: Animation,
        reduceMotion: Bool
    ) -> Animation? {
        MotionManager.animation(animation, reduceMotion: reduceMotion)
    }
}

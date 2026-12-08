import SwiftUI

/// Centralized animation curves and timing constants for MONEYVERSE.
///
/// All animations are subtle, deterministic, and paired with Reduce Motion
/// helpers so accessibility preferences are always respected.
public enum AppAnimations {
    public static let logoFadeDuration: Double = 0.65
    public static let orbitalExpandDuration: Double = 0.9
    public static let orbitalBreathingDuration: Double = 6.0
    public static let taglineRevealDelay: Double = 0.35
    public static let ctaRevealDelay: Double = 0.6

    /// Gentle editorial entrance curve.
    public static let editorialEaseOut = Animation.easeOut(duration: 0.45)

    /// Responsive spring for interactive controls and page indicators.
    public static let interactiveSpring = Animation.spring(response: 0.38, dampingFraction: 0.84)

    /// Continuous subtle orbital breathing animation.
    public static let orbitalBreath = Animation.easeInOut(duration: orbitalBreathingDuration)
        .repeatForever(autoreverses: true)

    /// Returns the provided animation when Reduce Motion is disabled, or `nil` when enabled.
    public static func respectingReduceMotion(
        _ animation: Animation,
        reduceMotion: Bool
    ) -> Animation? {
        reduceMotion ? nil : animation
    }
}

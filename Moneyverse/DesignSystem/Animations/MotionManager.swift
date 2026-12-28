import SwiftUI

/// Centralized helper for evaluating Reduce Motion across animations and transitions.
public enum MotionManager {
    /// Returns the animation when Reduce Motion is disabled, or `nil` when enabled.
    public static func animation(_ animation: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : animation
    }

    /// Executes `updates` with `animation` only when Reduce Motion is disabled.
    public static func perform(
        reduceMotion: Bool,
        animation: Animation = AnimationPresets.interactiveSpring,
        _ updates: () -> Void
    ) {
        if reduceMotion {
            updates()
        } else {
            withAnimation(animation, updates)
        }
    }
}

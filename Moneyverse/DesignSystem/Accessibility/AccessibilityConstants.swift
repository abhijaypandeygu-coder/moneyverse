import CoreGraphics

/// Centralized accessibility constants for MONEYVERSE.
public enum AccessibilityConstants {
    /// Minimum Apple HIG interactive touch target dimension (44 x 44 pt).
    public static let minTapTargetSize: CGFloat = 44

    /// Preferred minimum height for primary CTA buttons.
    public static let primaryButtonMinHeight: CGFloat = 54

    /// Preferred minimum height for secondary/tertiary controls.
    public static let secondaryButtonMinHeight: CGFloat = 48

    /// Standard card corner radius for consistent grouping.
    public static let cardCornerRadius: CGFloat = 16
}

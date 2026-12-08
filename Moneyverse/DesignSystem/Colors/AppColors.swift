import SwiftUI

/// Semantic color tokens for MONEYVERSE.
///
/// Colors adapt cleanly to light and dark appearances while preserving
/// WCAG-accessible contrast across editorial navy and ivory surfaces.
public enum AppColors {
    // MARK: - Brand & Surface Tokens

    /// Deep editorial navy used for the Welcome experience and dark-surface accents (#101C30).
    public static let backgroundNavy = Color(red: 16.0 / 255.0, green: 28.0 / 255.0, blue: 48.0 / 255.0)

    /// Warm editorial ivory used for primary reading surfaces (#F5F1E8).
    public static let backgroundIvory = Color(red: 245.0 / 255.0, green: 241.0 / 255.0, blue: 232.0 / 255.0)

    /// Refined gold accent for orbital motifs, highlights, and primary emphasis (#D8B56C).
    public static let accentGold = Color(red: 216.0 / 255.0, green: 181.0 / 255.0, blue: 108.0 / 255.0)

    /// Positive financial outcome / stability indicator (#76B99B).
    public static let positiveGreen = Color(red: 118.0 / 255.0, green: 185.0 / 255.0, blue: 155.0 / 255.0)

    /// Risk / caution / negative impact indicator (#E59A8D).
    public static let riskCoral = Color(red: 229.0 / 255.0, green: 154.0 / 255.0, blue: 141.0 / 255.0)

    // MARK: - Adaptive Semantic Surfaces & Text

    /// Primary surface background that adapts between warm ivory (light) and deep navy (dark).
    public static let primaryBackground = Color(
        light: backgroundIvory,
        dark: backgroundNavy
    )

    /// Elevated card surface (#FFFFFF in light mode, elevated navy in dark mode).
    public static let secondarySurface = Color(
        light: .white,
        dark: Color(red: 24.0 / 255.0, green: 40.0 / 255.0, blue: 66.0 / 255.0)
    )

    /// Subtle hairline border for cards and containers.
    public static let borderSubtle = Color(
        light: backgroundNavy.opacity(0.12),
        dark: Color.white.opacity(0.14)
    )

    /// High-contrast primary text for adaptive surfaces.
    public static let primaryText = Color(
        light: backgroundNavy,
        dark: backgroundIvory
    )

    /// Accessible muted neutral for secondary copy and metadata.
    public static let secondaryText = Color(
        light: Color(red: 72.0 / 255.0, green: 84.0 / 255.0, blue: 104.0 / 255.0),
        dark: Color(red: 186.0 / 255.0, green: 196.0 / 255.0, blue: 212.0 / 255.0)
    )

    /// Primary text on guaranteed dark navy surfaces (such as Welcome).
    public static let onNavyPrimaryText = backgroundIvory

    /// Secondary text on guaranteed dark navy surfaces (such as Welcome).
    public static let onNavySecondaryText = Color(red: 196.0 / 255.0, green: 205.0 / 255.0, blue: 220.0 / 255.0)

    /// Foreground text on gold buttons, maintaining high contrast.
    public static let onGoldText = backgroundNavy
}

// MARK: - Dynamic Light/Dark Color Helper

private extension Color {
    init(light: Color, dark: Color) {
        #if canImport(UIKit)
        self.init(uiColor: UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
        #elseif canImport(AppKit)
        self.init(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            return isDark ? NSColor(dark) : NSColor(light)
        })
        #else
        self = light
        #endif
    }
}

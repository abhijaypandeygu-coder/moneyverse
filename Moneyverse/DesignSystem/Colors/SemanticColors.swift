import SwiftUI

/// Adaptive semantic color tokens for MONEYVERSE.
///
/// Automatically resolves between light (Ivory/Navy) and dark (Navy/Ivory)
/// appearances while maintaining accessible contrast.
public enum SemanticColors {
    // MARK: - Core Brand Roles

    public static let primary = Color(adaptiveLight: BrandColors.navy, dark: BrandColors.ivory)
    public static let secondary = Color(adaptiveLight: BrandColors.secondaryGold, dark: BrandColors.gold)
    public static let accent = BrandColors.gold

    // MARK: - Backgrounds & Surfaces

    public static let background = Color(adaptiveLight: BrandColors.ivory, dark: BrandColors.navy)
    public static let backgroundSecondary = Color(adaptiveLight: BrandColors.ivorySecondary, dark: BrandColors.navyElevated)

    public static let surface = Color(adaptiveLight: .white, dark: BrandColors.navyElevated)
    public static let surfaceElevated = Color(adaptiveLight: .white, dark: BrandColors.navyMuted)
    public static let surfaceMuted = Color(adaptiveLight: BrandColors.ivoryMuted, dark: BrandColors.navyMuted)

    // MARK: - Typography

    public static let textPrimary = Color(adaptiveLight: BrandColors.navy, dark: BrandColors.ivory)
    public static let textSecondary = Color(adaptiveLight: BrandColors.slateNeutral, dark: BrandColors.mistNeutral)
    public static let textTertiary = Color(adaptiveLight: BrandColors.slateTertiary, dark: BrandColors.mistTertiary)

    // MARK: - Borders & Dividers

    public static let border = Color(
        adaptiveLight: BrandColors.navy.opacity(0.12),
        dark: BrandColors.ivory.opacity(0.14)
    )
    public static let divider = Color(
        adaptiveLight: BrandColors.navy.opacity(0.08),
        dark: BrandColors.ivory.opacity(0.10)
    )

    // MARK: - Semantic Status

    public static let positive = Color(adaptiveLight: BrandColors.positiveGreenAccessible, dark: BrandColors.positiveGreen)
    public static let positiveFill = BrandColors.positiveGreen
    public static let negative = Color(adaptiveLight: BrandColors.riskCoralAccessible, dark: BrandColors.riskCoral)
    public static let negativeFill = BrandColors.riskCoral
    public static let warning = Color(adaptiveLight: BrandColors.secondaryGold, dark: BrandColors.gold)
    public static let informational = Color(adaptiveLight: BrandColors.informationalBlue, dark: BrandColors.mistNeutral)

    // MARK: - Interaction States & Overlays

    public static let disabled = Color(
        adaptiveLight: BrandColors.navy.opacity(0.28),
        dark: BrandColors.ivory.opacity(0.28)
    )
    public static let overlay = BrandColors.navy.opacity(0.45)

    // MARK: - Fixed-Surface Contrast Helpers

    public static let onNavyPrimary = BrandColors.ivory
    public static let onNavySecondary = BrandColors.mistNeutral
    public static let onGold = BrandColors.navy
}

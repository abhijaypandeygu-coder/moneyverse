import SwiftUI

/// Immutable MONEYVERSE brand color palette.
///
/// All raw hex values are defined once here and referenced by `SemanticColors`.
public enum BrandColors {
    /// Primary dark brand color (#101C30).
    public static let navy = Color(hex: "#101C30")

    /// Primary light background (#F5F1E8).
    public static let ivory = Color(hex: "#F5F1E8")

    /// Primary gold accent (#D8B56C).
    public static let gold = Color(hex: "#D8B56C")

    /// Secondary restrained gold accent (#B89450).
    public static let secondaryGold = Color(hex: "#B89450")

    /// Positive financial outcomes (#76B99B).
    public static let positiveGreen = Color(hex: "#76B99B")

    /// Financial risk and warnings (#E59A8D).
    public static let riskCoral = Color(hex: "#E59A8D")

    // MARK: - Supporting Tonal Neutrals (Derived for Adaptive Surfaces)

    /// Elevated deep navy surface for dark mode cards (#182842).
    public static let navyElevated = Color(hex: "#182842")

    /// Muted deep navy surface for dark mode subtle containers (#1F3354).
    public static let navyMuted = Color(hex: "#1F3354")

    /// Warm neutral secondary background for light mode (#EDE7DA).
    public static let ivorySecondary = Color(hex: "#EDE7DA")

    /// Warm muted neutral surface for light mode (#E3DDD0).
    public static let ivoryMuted = Color(hex: "#E3DDD0")

    /// Accessible slate neutral for secondary text on light surfaces (#485468).
    public static let slateNeutral = Color(hex: "#485468")

    /// Accessible cool neutral for secondary text on dark surfaces (#BAC4D4).
    public static let mistNeutral = Color(hex: "#BAC4D4")

    /// Accessible tertiary text on light surfaces (#667387).
    public static let slateTertiary = Color(hex: "#667387")

    /// Accessible tertiary text on dark surfaces (#8E9BB0).
    public static let mistTertiary = Color(hex: "#8E9BB0")

    /// High-contrast positive green for light-surface badges and text (#2E6F54).
    public static let positiveGreenAccessible = Color(hex: "#2E6F54")

    /// High-contrast risk coral for light-surface badges and text (#9E473A).
    public static let riskCoralAccessible = Color(hex: "#9E473A")

    /// Informational slate blue (#5A84B8).
    public static let informationalBlue = Color(hex: "#5A84B8")
}

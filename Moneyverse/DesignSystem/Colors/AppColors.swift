import SwiftUI

/// Compatibility facade bridging Module 1 `AppColors` references to Module 2
/// `BrandColors` and `SemanticColors` without duplicating color values.
public enum AppColors {
    public static let backgroundNavy = BrandColors.navy
    public static let backgroundIvory = BrandColors.ivory
    public static let accentGold = BrandColors.gold
    public static let secondaryGold = BrandColors.secondaryGold
    public static let positiveGreen = BrandColors.positiveGreen
    public static let riskCoral = BrandColors.riskCoral

    public static let primaryBackground = SemanticColors.background
    public static let secondarySurface = SemanticColors.surface
    public static let borderSubtle = SemanticColors.border
    public static let primaryText = SemanticColors.textPrimary
    public static let secondaryText = SemanticColors.textSecondary

    public static let onNavyPrimaryText = SemanticColors.onNavyPrimary
    public static let onNavySecondaryText = SemanticColors.onNavySecondary
    public static let onGoldText = SemanticColors.onGold
}

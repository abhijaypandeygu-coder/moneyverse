import SwiftUI

/// Unified typography facade for MONEYVERSE.
///
/// Preserves Module 1 token names while exposing the complete Module 2 `FontStyles` hierarchy.
public enum AppTypography {
    public static let brandWordmark = FontStyles.appWordmark
    public static let editorialTitle = FontStyles.welcomeHeadline
    public static let sectionHeading = FontStyles.sectionHeading
    public static let bodyMedium = FontStyles.bodyPrimary
    public static let bodyRegular = FontStyles.bodySecondary
    public static let metadataLabel = FontStyles.metadataLabel
    public static let buttonLabel = FontStyles.buttonLabel

    public static let worldHeadline = FontStyles.worldHeadline
    public static let balanceLarge = FontStyles.balanceLarge
    public static let simulationResult = FontStyles.simulationResult
    public static let screenHeading = FontStyles.screenHeading
    public static let cardTitle = FontStyles.cardTitle
    public static let subsectionHeading = FontStyles.subsectionHeading
    public static let worldTitle = FontStyles.worldTitle
    public static let currencyBalance = FontStyles.currencyBalance
    public static let currencyLineItem = FontStyles.currencyLineItem
    public static let percentage = FontStyles.percentage
    public static let financialDelta = FontStyles.financialDelta
    public static let largeStatistic = FontStyles.largeStatistic
    public static let timestamp = FontStyles.timestamp
}

public extension View {
    /// Applies consistent uppercase tracking for metadata eyebrow labels.
    func moneyverseMetadataStyle() -> some View {
        moneyverseTypography(.metadataLabel)
    }
}

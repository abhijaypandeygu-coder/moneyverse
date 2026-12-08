import SwiftUI

/// Editorial typography scale for MONEYVERSE.
///
/// Uses Dynamic Type-friendly `Font.TextStyle` scaling so text adapts cleanly
/// across iPadOS, iOS, and user accessibility size preferences.
public enum AppTypography {
    /// Brand wordmark style for the Welcome screen.
    public static let brandWordmark = Font.system(.largeTitle, design: .serif).weight(.semibold)

    /// Large editorial heading for screen titles and hero statements.
    public static let editorialTitle = Font.system(.title, design: .serif).weight(.semibold)

    /// Clear section heading for cards, worlds, and subsections.
    public static let sectionHeading = Font.system(.title3, design: .default).weight(.semibold)

    /// Medium-weight body text for descriptions and narrative copy.
    public static let bodyMedium = Font.system(.body, design: .default).weight(.medium)

    /// Standard body text for longer supporting copy and disclaimers.
    public static let bodyRegular = Font.system(.callout, design: .default).weight(.regular)

    /// Small uppercase metadata label style.
    public static let metadataLabel = Font.system(.caption, design: .default).weight(.semibold)

    /// Prominent button label typography.
    public static let buttonLabel = Font.system(.headline, design: .default).weight(.semibold)
}

public extension View {
    /// Applies consistent uppercase tracking for metadata eyebrow labels.
    func moneyverseMetadataStyle() -> some View {
        self
            .font(AppTypography.metadataLabel)
            .textCase(.uppercase)
            .tracking(1.4)
    }
}

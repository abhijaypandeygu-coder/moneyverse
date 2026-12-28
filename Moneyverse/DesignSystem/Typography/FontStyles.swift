import SwiftUI

/// Centralized font definitions for MONEYVERSE across display, editorial headings,
/// body copy, metadata, and monospaced financial figures.
public enum FontStyles {
    // MARK: - Display Typography

    public static let appWordmark = Font.system(.largeTitle, design: .serif).weight(.semibold)
    public static let welcomeHeadline = Font.system(.title, design: .serif).weight(.semibold)
    public static let worldHeadline = Font.system(.largeTitle, design: .serif).weight(.bold)
    public static let balanceLarge = Font.system(.largeTitle, design: .default).weight(.bold).monospacedDigit()
    public static let simulationResult = Font.system(.title, design: .default).weight(.semibold).monospacedDigit()

    // MARK: - Section & Card Headings

    public static let screenHeading = Font.system(.title2, design: .serif).weight(.semibold)
    public static let sectionHeading = Font.system(.title3, design: .default).weight(.semibold)
    public static let cardTitle = Font.system(.headline, design: .default).weight(.semibold)
    public static let subsectionHeading = Font.system(.subheadline, design: .default).weight(.semibold)
    public static let worldTitle = Font.system(.title2, design: .serif).weight(.bold)

    // MARK: - Body Typography

    public static let bodyPrimary = Font.system(.body, design: .default).weight(.medium)
    public static let bodySecondary = Font.system(.callout, design: .default).weight(.regular)
    public static let descriptiveParagraph = Font.system(.body, design: .default).weight(.regular)
    public static let instruction = Font.system(.subheadline, design: .default).weight(.medium)
    public static let explanation = Font.system(.callout, design: .default).weight(.regular)

    // MARK: - Captions & Metadata

    public static let caption = Font.system(.caption, design: .default).weight(.regular)
    public static let metadataLabel = Font.system(.caption, design: .default).weight(.semibold)
    public static let timestamp = Font.system(.caption2, design: .default).weight(.regular).monospacedDigit()
    public static let navigationLabel = Font.system(.caption, design: .default).weight(.medium)

    // MARK: - Financial Typography

    public static let currencyBalance = Font.system(.title2, design: .default).weight(.bold).monospacedDigit()
    public static let currencyLineItem = Font.system(.body, design: .default).weight(.semibold).monospacedDigit()
    public static let percentage = Font.system(.subheadline, design: .default).weight(.semibold).monospacedDigit()
    public static let financialDelta = Font.system(.callout, design: .default).weight(.semibold).monospacedDigit()
    public static let largeStatistic = Font.system(.title, design: .default).weight(.bold).monospacedDigit()

    // MARK: - Interactive Controls

    public static let buttonLabel = Font.system(.headline, design: .default).weight(.semibold)
}

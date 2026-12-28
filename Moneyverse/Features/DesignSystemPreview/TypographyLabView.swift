import SwiftUI

/// Wraps the DesignSystem `TypographyPreviewView` inside the Preview Lab.
public struct TypographyLabView: View {
    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            SectionHeader("Typography Hierarchy", eyebrow: "Dynamic Type & Monospaced Digits")

            StandardCard {
                TypographyPreviewView()
            }
        }
    }
}

import SwiftUI

/// Consistent section header with optional eyebrow metadata and trailing action.
public struct SectionHeader<Trailing: View>: View {
    private let eyebrow: String?
    private let title: String
    private let trailing: Trailing

    public init(
        _ title: String,
        eyebrow: String? = nil,
        @ViewBuilder trailing: () -> Trailing = { EmptyView() }
    ) {
        self.title = title
        self.eyebrow = eyebrow
        self.trailing = trailing()
    }

    public var body: some View {
        HStack(alignment: .lastTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                if let eyebrow {
                    Text(eyebrow)
                        .moneyverseTypography(.metadataLabel)
                        .foregroundStyle(SemanticColors.accent)
                }

                Text(title)
                    .moneyverseTypography(.sectionHeading)
                    .foregroundStyle(SemanticColors.textPrimary)
                    .accessibilityAddTraits(.isHeader)
            }

            Spacer(minLength: 8)

            trailing
        }
    }
}

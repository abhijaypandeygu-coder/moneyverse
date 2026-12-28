import SwiftUI

/// Financial goal progress indicator pairing monospaced current/target figures with a bar.
public struct FinancialProgressIndicator: View {
    private let title: String
    private let currentAmount: String
    private let targetAmount: String
    private let progress: Double

    public init(
        title: String,
        currentAmount: String,
        targetAmount: String,
        progress: Double
    ) {
        self.title = title
        self.currentAmount = currentAmount
        self.targetAmount = targetAmount
        self.progress = min(max(0.0, progress), 1.0)
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack {
                    Text(title)
                        .moneyverseTypography(.cardTitle)
                        .foregroundStyle(SemanticColors.textPrimary)
                    Spacer()
                    Text("\(currentAmount) / \(targetAmount)")
                        .moneyverseTypography(.currencyLineItem)
                        .foregroundStyle(SemanticColors.textSecondary)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .moneyverseTypography(.cardTitle)
                        .foregroundStyle(SemanticColors.textPrimary)
                    Text("\(currentAmount) / \(targetAmount)")
                        .moneyverseTypography(.currencyLineItem)
                        .foregroundStyle(SemanticColors.textSecondary)
                }
            }

            LinearProgressBar(
                progress: progress,
                label: title,
                tint: progress >= 1.0 ? SemanticColors.positive : SemanticColors.accent
            )
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue("\(currentAmount) of \(targetAmount), \(Int((progress * 100).rounded())) percent")
    }
}

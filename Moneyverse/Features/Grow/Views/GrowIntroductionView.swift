import SwiftUI

/// World 03 — GROW introduction screen.
public struct GrowIntroductionView: View {
    private let currentState: FinancialState
    private let onStart: () -> Void

    public init(currentState: FinancialState, onStart: @escaping () -> Void) {
        self.currentState = currentState
        self.onStart = onStart
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            CategoryLabel("WORLD 03 • GROW", systemImage: "chart.line.uptrend.xyaxis")

            Text("Your future is shaped by what you do with today.")
                .moneyverseTypography(.worldHeadline)
                .foregroundStyle(SemanticColors.textPrimary)
                .accessibilityAddTraits(.isHeader)

            ElevatedCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Experiment with saving habits, simple vs compound interest, periodic contributions, and inflation.")
                        .moneyverseTypography(.bodyPrimary)
                        .foregroundStyle(SemanticColors.textPrimary)

                    Text("Only confirmed savings allocations update your simulation balance. All long-term projections are illustrative educational models—not guaranteed returns.")
                        .moneyverseTypography(.bodySecondary)
                        .foregroundStyle(SemanticColors.textSecondary)
                }
            }

            FinancialCard(
                title: "Current Savings Reserve",
                formattedAmount: currentState.savings.formatted(),
                subtitle: "Available cash: \(currentState.availableCash.formatted())"
            )

            PrimaryButton("Enter Growth Lab", systemImage: "arrow.right", action: onStart)
        }
    }
}

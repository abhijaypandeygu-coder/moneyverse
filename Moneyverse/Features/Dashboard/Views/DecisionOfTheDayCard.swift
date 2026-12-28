import SwiftUI

/// Illustrative daily financial prompt connecting the Dashboard to a relevant world.
public struct DecisionOfTheDayCard: View {
    private let decision: DailyDecision
    private let onExplore: () -> Void

    public init(decision: DailyDecision, onExplore: @escaping () -> Void) {
        self.decision = decision
        self.onExplore = onExplore
    }

    public var body: some View {
        ElevatedCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    CategoryLabel("Decision of the Day", systemImage: "sparkles")
                    Spacer()
                    InformationBadge(decision.world.title, systemImage: decision.world.systemImage)
                }

                Text(decision.situation)
                    .moneyverseTypography(.bodyPrimary)
                    .foregroundStyle(SemanticColors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                Text(decision.prompt)
                    .moneyverseTypography(.instruction)
                    .foregroundStyle(SemanticColors.accent)
                    .fixedSize(horizontal: false, vertical: true)

                PrimaryButton(decision.actionTitle, systemImage: "arrow.right") {
                    onExplore()
                }
            }
        }
    }
}

import SwiftUI

/// Step 1: Narrative introduction to "The First ₹10,000" survival challenge.
public struct ScenarioIntroductionView: View {
    private let scenario: SurviveScenario
    private let initialState: FinancialState
    private let objectives: [ScenarioObjective]
    private let onStart: () -> Void

    public init(
        scenario: SurviveScenario,
        initialState: FinancialState,
        objectives: [ScenarioObjective],
        onStart: @escaping () -> Void
    ) {
        self.scenario = scenario
        self.initialState = initialState
        self.objectives = objectives
        self.onStart = onStart
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            CategoryLabel("WORLD 01 • SURVIVE", systemImage: "shield.lefthalf.filled")

            Text(scenario.title)
                .moneyverseTypography(.worldHeadline)
                .foregroundStyle(SemanticColors.textPrimary)
                .accessibilityAddTraits(.isHeader)

            Text(scenario.narrative.headline)
                .moneyverseTypography(.sectionHeading)
                .foregroundStyle(SemanticColors.accent)

            ElevatedCard {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(scenario.narrative.paragraphs, id: \.self) { paragraph in
                        Text(paragraph)
                            .moneyverseTypography(.bodyPrimary)
                            .foregroundStyle(SemanticColors.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Text(scenario.narrative.coreQuestion)
                        .moneyverseTypography(.instruction)
                        .foregroundStyle(SemanticColors.accent)
                }
            }

            FinancialCard(
                title: "Starting Available Cash",
                formattedAmount: initialState.availableCash.formatted(),
                subtitle: "Savings: \(initialState.savings.formatted()) • Debt: \(initialState.debt.formatted())"
            )

            VStack(alignment: .leading, spacing: 10) {
                SectionHeader("Scenario Objectives", eyebrow: "Your Mission")

                StandardCard {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(objectives) { objective in
                            HStack(spacing: 10) {
                                Image(systemName: objective.isCompleted ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(objective.isCompleted ? SemanticColors.positive : SemanticColors.accent)
                                    .accessibilityHidden(true)

                                Text(objective.title)
                                    .moneyverseTypography(.bodySecondary)
                                    .foregroundStyle(SemanticColors.textPrimary)
                            }
                        }
                    }
                }
            }

            PrimaryButton("Start Monthly Simulation", systemImage: "arrow.right", action: onStart)
        }
    }
}

import SwiftUI

/// Interactive Story Hub showcasing Module 11's branching Narrative Engine,
/// character dialogue, conditional transitions, and Module 4 financial execution.
public struct ScenarioHubView: View {
    @State private var viewModel: ScenarioHubViewModel
    private let soundManager: SoundManager
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(coordinator: AppCoordinator) {
        let vm = ScenarioHubViewModel(financialStateService: coordinator.financialStateService)
        self._viewModel = State(initialValue: vm)
        self.soundManager = coordinator.dependencies.soundManager
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                if let errorMessage = viewModel.errorMessage {
                    StandardCard(borderColor: SemanticColors.negative.opacity(0.6)) {
                        HStack(spacing: 10) {
                            RiskBadge("Notice")
                            Text(errorMessage)
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textPrimary)
                        }
                    }
                }

                if viewModel.activeScenario != nil {
                    activeStoryView
                        .transition(AnimationPresets.screenTransition(reduceMotion: reduceMotion))
                } else {
                    catalogView
                        .transition(AnimationPresets.screenTransition(reduceMotion: reduceMotion))
                }
            }
            .padding(20)
            .frame(maxWidth: 860)
            .frame(maxWidth: .infinity)
            .animation(
                MotionManager.animation(AnimationPresets.editorialEaseOut, reduceMotion: reduceMotion),
                value: viewModel.activeScenario?.id
            )
        }
        .moneyverseBackground(.simulation)
        .navigationTitle("STORIES")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private var catalogView: some View {
        VStack(alignment: .leading, spacing: 18) {
            CategoryLabel("SCENARIO & NARRATIVE ENGINE", systemImage: "text.book.closed.fill")

            Text("Your choices don't just change the outcome. They change the story.")
                .moneyverseTypography(.worldHeadline)
                .foregroundStyle(SemanticColors.textPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    filterChip(title: "All", isSelected: viewModel.selectedDifficulty == nil) {
                        viewModel.selectedDifficulty = nil
                    }
                    ForEach(ScenarioDifficulty.allCases) { difficulty in
                        filterChip(title: difficulty.rawValue, isSelected: viewModel.selectedDifficulty == difficulty) {
                            viewModel.selectedDifficulty = difficulty
                        }
                    }
                }
            }

            ForEach(viewModel.filteredScenarios) { scenario in
                let status = viewModel.status(for: scenario)
                Button {
                    soundManager.play(status == .locked ? .warning : .confirm)
                    viewModel.startOrResumeScenario(scenario)
                } label: {
                    ElevatedCard(padding: 16) {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                CategoryLabel("\(scenario.world.title) • \(scenario.difficulty.rawValue)", systemImage: scenario.world.systemImage)
                                Spacer()
                                statusBadge(for: status)
                            }
                            Text(scenario.title)
                                .moneyverseTypography(.sectionHeading)
                                .foregroundStyle(SemanticColors.textPrimary)
                            Text(scenario.summary)
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textSecondary)
                                .multilineTextAlignment(.leading)
                            Text("~\(scenario.metadata.estimatedMinutes) min • \(scenario.category.rawValue)")
                                .moneyverseTypography(.caption)
                                .foregroundStyle(SemanticColors.textTertiary)
                        }
                    }
                }
                .buttonStyle(PressFeedbackButtonStyle())
            }
        }
    }

    @ViewBuilder
    private var activeStoryView: some View {
        if let scenario = viewModel.activeScenario,
           let event = viewModel.currentEvent,
           let session = viewModel.activeSession {
            VStack(alignment: .leading, spacing: 18) {
                BackNavigationButton(title: "Stories") {
                    soundManager.play(.tap)
                    viewModel.closeActiveScenario()
                }

                CategoryLabel("\(scenario.title) • \(scenario.world.title)")

                if let character = viewModel.currentCharacter {
                    StandardCard(padding: 14) {
                        HStack(spacing: 12) {
                            Image(systemName: character.systemImage)
                                .font(.title2)
                                .foregroundStyle(SemanticColors.accent)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(character.displayName)
                                    .moneyverseTypography(.cardTitle)
                                    .foregroundStyle(SemanticColors.textPrimary)
                                Text(character.role.rawValue)
                                    .moneyverseTypography(.caption)
                                    .foregroundStyle(SemanticColors.textSecondary)
                            }
                        }
                    }
                }

                ElevatedCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(event.title)
                            .moneyverseTypography(.screenHeading)
                            .foregroundStyle(SemanticColors.textPrimary)

                        Text(viewModel.renderedBody(for: event))
                            .moneyverseTypography(.bodyPrimary)
                            .foregroundStyle(SemanticColors.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                if let outcomeText = session.lastOutcomeText,
                   let takeaway = session.lastTakeawayText {
                    InsightCard(
                        category: "Last Outcome",
                        title: outcomeText,
                        explanation: takeaway,
                        sentiment: .positive
                    )
                }

                if !event.choices.isEmpty {
                    ForEach(event.choices) { choice in
                        let available = viewModel.isChoiceAvailable(choice)
                        DecisionCard(
                            title: choice.title,
                            description: available ? choice.description : "\(choice.description) (Requirements not met)",
                            isSelected: false
                        ) {
                            soundManager.play(.ripple)
                            viewModel.selectChoice(choice)
                        }
                        .disabled(!available)
                        .opacity(available ? 1.0 : 0.55)
                    }
                } else if event.isTerminal {
                    SuccessBadge("Scenario Completed")
                    PrimaryButton("Back to Stories", systemImage: "books.vertical.fill") {
                        soundManager.play(.levelComplete)
                        viewModel.closeActiveScenario()
                    }
                } else {
                    PrimaryButton("Continue", systemImage: "arrow.right") {
                        soundManager.play(.confirm)
                        viewModel.advanceLinearEvent()
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func statusBadge(for status: ScenarioStatus) -> some View {
        switch status {
        case .locked:
            StatusBadge(status.rawValue, systemImage: "lock.fill", tone: .neutral)
        case .available:
            StatusBadge(status.rawValue, tone: .informational)
        case .inProgress:
            StatusBadge(status.rawValue, tone: .warning)
        case .completed:
            SuccessBadge(status.rawValue)
        }
    }

    private func filterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(FontStyles.navigationLabel)
                .foregroundStyle(isSelected ? SemanticColors.onGold : SemanticColors.textPrimary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(isSelected ? SemanticColors.accent : SemanticColors.surface)
                .overlay(Capsule().stroke(isSelected ? SemanticColors.accent : SemanticColors.border, lineWidth: 1))
                .clipShape(Capsule())
        }
        .buttonStyle(PressFeedbackButtonStyle())
    }
}

import SwiftUI

/// Interactive Story Hub showcasing Module 11's branching Narrative Engine,
/// character dialogue, conditional transitions, and Module 4 financial execution.
public struct ScenarioHubView: View {
    @State private var viewModel: ScenarioHubViewModel
    @State private var isReelsMode = true
    @State private var narrator = ReelSpeechNarrator()
    private let soundManager: SoundManager
    private let languageManager: LanguageManager
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(coordinator: AppCoordinator) {
        let vm = ScenarioHubViewModel(financialStateService: coordinator.financialStateService)
        self._viewModel = State(initialValue: vm)
        self.soundManager = coordinator.dependencies.soundManager
        self.languageManager = coordinator.dependencies.languageManager
    }

    public var body: some View {
        Group {
            if viewModel.activeScenario != nil {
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
                        activeStoryView
                            .transition(AnimationPresets.screenTransition(reduceMotion: reduceMotion))
                    }
                    .padding(20)
                    .frame(maxWidth: 860)
                    .frame(maxWidth: .infinity)
                }
            } else if isReelsMode {
                storyReelsFeed
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        catalogView
                    }
                    .padding(20)
                    .frame(maxWidth: 860)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .moneyverseBackground(.simulation)
        .navigationTitle(languageManager.copy.storiesTitle)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            if viewModel.activeScenario == nil {
                ToolbarItem(placement: .automatic) {
                    Button {
                        soundManager.play(.tap)
                        withAnimation(MotionManager.animation(.spring(response: 0.35, dampingFraction: 0.8), reduceMotion: reduceMotion)) {
                            isReelsMode.toggle()
                        }
                    } label: {
                        Label(isReelsMode ? "Library" : "Reels", systemImage: isReelsMode ? "list.bullet.rectangle" : "play.rectangle.fill")
                            .font(.caption.weight(.semibold))
                    }
                }
            }
        }
        .onDisappear {
            narrator.stop()
        }
    }

    private var storyReelsFeed: some View {
        let stories = viewModel.filteredScenarios
        return ZStack(alignment: .top) {
            GeometryReader { geo in
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 0) {
                        ForEach(Array(stories.enumerated()), id: \.element.id) { index, scenario in
                            storyReelCard(scenario: scenario, index: index, total: stories.count)
                                .frame(width: geo.size.width, height: geo.size.height)
                                .containerRelativeFrame(.vertical)
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.paging)
            }

            if let errorMessage = viewModel.errorMessage {
                StandardCard(borderColor: SemanticColors.negative.opacity(0.8)) {
                    HStack(spacing: 10) {
                        RiskBadge("Locked")
                        Text(errorMessage)
                            .moneyverseTypography(.bodySecondary)
                            .foregroundStyle(SemanticColors.textPrimary)
                        Spacer()
                        Button {
                            viewModel.errorMessage = nil
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(SemanticColors.textSecondary)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
            }
        }
    }

    private func storyReelCard(scenario: NarrativeScenario, index: Int, total: Int) -> some View {
        let status = viewModel.status(for: scenario)

        return ZStack {
            LinearGradient(
                colors: storyGradient(for: scenario.world),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            AmbientParticleFieldView(density: 20, accentColor: BrandColors.gold, showRipples: true)

            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    StatusBadge("\(scenario.world.title) · \(index + 1)/\(total)", tone: .informational)
                    Spacer()
                    statusBadge(for: status)
                }

                Spacer()

                HStack {
                    Spacer()
                    ReelVectorArtworkView(id: scenario.id, world: scenario.world, index: index)
                    Spacer()
                }
                .padding(.vertical, 6)

                Text(scenario.difficulty.rawValue.uppercased())
                    .font(.caption.weight(.bold))
                    .tracking(2.0)
                    .foregroundStyle(BrandColors.gold)

                Text(scenario.title)
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(BrandColors.ivory)
                    .fixedSize(horizontal: false, vertical: true)

                Text(scenario.summary)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(BrandColors.ivory.opacity(0.9))
                    .lineSpacing(5)

                let isNarrating = narrator.activeCardID == scenario.id && narrator.isSpeaking
                let isLocked = status == .locked
                HStack(spacing: 12) {
                    PrimaryButton(
                        isLocked ? "Locked Story" : (status == .inProgress ? "Resume Story" : "Play Interactive Story"),
                        systemImage: isLocked ? "lock.fill" : "play.fill",
                        style: .goldOnDark
                    ) {
                        narrator.stop()
                        soundManager.play(isLocked ? .warning : .confirm)
                        viewModel.startOrResumeScenario(scenario)
                    }
                    .frame(maxWidth: 300)

                    Button {
                        soundManager.play(.tap)
                        let script = "\(scenario.title). \(scenario.summary)"
                        narrator.toggle(cardID: scenario.id, text: script, speechLocale: languageManager.selectedLanguage.speechLocale)
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: isNarrating ? "speaker.wave.3.fill" : "speaker.wave.2.fill")
                                .symbolEffect(.pulse, isActive: isNarrating)
                            Text(isNarrating ? languageManager.copy.stop : languageManager.copy.listen)
                                .font(.subheadline.weight(.semibold))
                        }
                        .foregroundStyle(isNarrating ? BrandColors.navy : BrandColors.gold)
                        .padding(.horizontal, 18)
                        .frame(minHeight: 52)
                        .background(isNarrating ? BrandColors.gold : Color.white.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .accessibilityLabel(isNarrating ? "Stop story narration" : "Listen to story summary")
                }
                .padding(.top, 6)

                HStack {
                    Image(systemName: "chevron.up")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(BrandColors.ivory.opacity(0.55))
                        .moneyverseFloating(amplitude: 3, duration: 1.6)
                    Text(index < total - 1 ? languageManager.copy.swipeNext : "End of Story Reels")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(BrandColors.ivory.opacity(0.6))
                }
                .padding(.top, 4)
            }
            .padding(28)
            .frame(maxWidth: 760, alignment: .leading)
        }
    }

    private func storyGradient(for world: WorldIdentifier) -> [Color] {
        switch world {
        case .detect: return [Color(hex: "1C152B"), Color(hex: "2F2240"), Color(hex: "101C30")]
        case .grow: return [Color(hex: "0D2426"), Color(hex: "1A3E36"), Color(hex: "101C30")]
        case .ripple: return [Color(hex: "101C30"), Color(hex: "1D3557"), Color(hex: "111D30")]
        case .survive: return [BrandColors.navy, BrandColors.navyElevated]
        }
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

import SwiftUI

/// Central dashboard for Module 9 — LEARN: personalized lessons, concept library,
/// scam safety education, contextual feedback, and evidence-based reflection.
public struct LearnDashboardView: View {
    @State private var viewModel: LearnViewModel
    @State private var isReelsMode = true
    @State private var likedLessonIDs: Set<String> = []
    @State private var narrator = ReelSpeechNarrator()
    private let soundManager: SoundManager
    private let languageManager: LanguageManager
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(coordinator: AppCoordinator) {
        let vm = LearnViewModel(financialStateService: coordinator.financialStateService)
        self._viewModel = State(initialValue: vm)
        self.soundManager = coordinator.dependencies.soundManager
        self.languageManager = coordinator.dependencies.languageManager
    }

    public var body: some View {
        Group {
            if isReelsMode {
                learnReelsFeed
            } else {
                classicLearnScrollView
            }
        }
        .moneyverseBackground(.dashboard)
        .navigationTitle(languageManager.copy.learnTitle)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button {
                    soundManager.play(.tap)
                    withAnimation(MotionManager.animation(.spring(response: 0.35, dampingFraction: 0.8), reduceMotion: reduceMotion)) {
                        isReelsMode.toggle()
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: isReelsMode ? "list.bullet.rectangle" : "play.rectangle.fill")
                        Text(isReelsMode ? "Library" : "Reels")
                    }
                    .font(.caption.weight(.bold))
                    .foregroundStyle(BrandColors.gold)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(BrandColors.navy)
                    .clipShape(Capsule())
                }
            }
        }
        .sheet(item: $viewModel.activeLesson) { lesson in
            LessonDetailView(
                lesson: lesson,
                status: viewModel.status(for: lesson)
            ) {
                soundManager.play(.success)
                viewModel.completeLesson(lesson)
            }
        }
        .sheet(item: $viewModel.activeConcept) { concept in
            ConceptDetailView(
                concept: concept,
                relatedConcepts: viewModel.relatedConcepts(for: concept)
            ) { related in
                soundManager.play(.tap)
                viewModel.openConcept(related)
            }
        }
        .onDisappear {
            narrator.stop()
        }
    }

    private var reelLessons: [Lesson] {
        LessonLibrary.allLessons.filter { $0.world != .survive }
    }

    private var learnReelsFeed: some View {
        GeometryReader { geo in
            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(Array(reelLessons.enumerated()), id: \.element.id) { index, lesson in
                        learnReelCard(lesson: lesson, index: index, total: reelLessons.count)
                            .frame(width: geo.size.width, height: geo.size.height)
                            .containerRelativeFrame(.vertical)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
        }
    }

    private func learnReelCard(lesson: Lesson, index: Int, total: Int) -> some View {
        let isCompleted = viewModel.status(for: lesson) == .completed
        let isLiked = likedLessonIDs.contains(lesson.id)
        let activeLang = languageManager.selectedLanguage
        let reelText = ReelContentLocalizer.localize(lesson: lesson, for: activeLang)

        return ZStack {
            LinearGradient(
                colors: reelGradient(for: lesson.world),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            AmbientParticleFieldView(density: 18, accentColor: BrandColors.gold, showRipples: true)

            HStack(alignment: .bottom, spacing: 16) {
                // Main Reel Story Content
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        StatusBadge("\(lesson.world.title) · \(index + 1)/\(total)", tone: .informational)
                        Spacer()
                        Text(lesson.duration.rawValue)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(BrandColors.gold)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.black.opacity(0.28))
                            .clipShape(Capsule())
                    }

                    Spacer()

                    HStack {
                        Spacer()
                        ReelVectorArtworkView(id: lesson.id, world: lesson.world, index: index)
                        Spacer()
                    }
                    .padding(.vertical, 4)

                    Text(reelText.title)
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(BrandColors.ivory)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(reelText.explanation)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(BrandColors.ivory.opacity(0.92))
                        .lineSpacing(5)

                    VStack(alignment: .leading, spacing: 6) {
                        Text(ReelContentLocalizer.realExampleLabel(for: activeLang))
                            .font(.caption2.weight(.bold))
                            .tracking(1.2)
                            .foregroundStyle(BrandColors.gold)
                        Text(reelText.example)
                            .font(.subheadline)
                            .foregroundStyle(BrandColors.ivory.opacity(0.88))
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white.opacity(0.09))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(BrandColors.gold.opacity(0.32), lineWidth: 1)
                    )

                    HStack(spacing: 8) {
                        Image(systemName: "sparkles")
                            .foregroundStyle(BrandColors.gold)
                        Text(reelText.takeaway)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(BrandColors.gold)
                    }

                    HStack {
                        Image(systemName: "chevron.up")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(BrandColors.ivory.opacity(0.55))
                            .moneyverseFloating(amplitude: 3, duration: 1.6)
                        Text(index < total - 1 ? languageManager.copy.swipeNext : ReelContentLocalizer.actionLabel("end", for: activeLang))
                            .font(.caption.weight(.medium))
                            .foregroundStyle(BrandColors.ivory.opacity(0.6))
                    }
                    .padding(.top, 4)
                }
                .padding(.vertical, 28)
                .padding(.leading, 24)
                .frame(maxWidth: .infinity, alignment: .leading)

                // Right-side Reels Action Rail
                VStack(spacing: 22) {
                    let isNarrating = narrator.activeCardID == lesson.id && narrator.isSpeaking
                    Button {
                        soundManager.play(.tap)
                        let script = "\(reelText.title). \(reelText.explanation) \(reelText.example) \(reelText.takeaway)"
                        narrator.toggle(cardID: lesson.id, text: script, speechLocale: activeLang.speechLocale)
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: isNarrating ? "speaker.wave.3.fill" : "speaker.wave.2")
                                .font(.title2.weight(.semibold))
                                .foregroundStyle(isNarrating ? BrandColors.gold : BrandColors.ivory)
                                .symbolEffect(.pulse, isActive: isNarrating)
                            Text(isNarrating ? languageManager.copy.stop : languageManager.copy.listen)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(BrandColors.ivory.opacity(0.85))
                        }
                    }
                    .accessibilityLabel(isNarrating ? "Stop audio narration" : "Listen to lesson audio")

                    Button {
                        soundManager.play(.tap)
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.55)) {
                            if isLiked {
                                likedLessonIDs.remove(lesson.id)
                            } else {
                                likedLessonIDs.insert(lesson.id)
                            }
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: isLiked ? "heart.fill" : "heart")
                                .font(.title2.weight(.semibold))
                                .foregroundStyle(isLiked ? BrandColors.riskCoral : BrandColors.ivory)
                                .scaleEffect(isLiked ? 1.18 : 1.0)
                            Text(isLiked ? ReelContentLocalizer.actionLabel("saved", for: activeLang) : ReelContentLocalizer.actionLabel("save", for: activeLang))
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(BrandColors.ivory.opacity(0.85))
                        }
                    }
                    .accessibilityLabel(isLiked ? "Remove from saved" : "Save lesson")

                    Button {
                        soundManager.play(.success)
                        viewModel.completeLesson(lesson)
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: isCompleted ? "checkmark.circle.fill" : "checkmark.circle")
                                .font(.title2.weight(.semibold))
                                .foregroundStyle(isCompleted ? BrandColors.positiveGreen : BrandColors.ivory)
                            Text(isCompleted ? ReelContentLocalizer.actionLabel("done", for: activeLang) : ReelContentLocalizer.actionLabel("mark", for: activeLang))
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(BrandColors.ivory.opacity(0.85))
                        }
                    }
                    .accessibilityLabel(isCompleted ? "Lesson completed" : "Mark lesson complete")

                    Button {
                        soundManager.play(.confirm)
                        viewModel.openLesson(lesson)
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: "book.fill")
                                .font(.title2.weight(.semibold))
                                .foregroundStyle(BrandColors.gold)
                            Text(ReelContentLocalizer.actionLabel("read", for: activeLang))
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(BrandColors.ivory.opacity(0.85))
                        }
                    }
                    .accessibilityLabel("Open full lesson details")
                }
                .padding(.trailing, 20)
                .padding(.bottom, 42)
            }
            .frame(maxWidth: 900)
            .padding(.horizontal, 8)
        }
    }

    private func reelGradient(for world: WorldIdentifier) -> [Color] {
        switch world {
        case .detect: return [Color(hex: "101C30"), Color(hex: "2B2038"), Color(hex: "131F33")]
        case .grow: return [Color(hex: "0F242B"), Color(hex: "183A35"), Color(hex: "101C30")]
        case .ripple: return [Color(hex: "101C30"), Color(hex: "26334D"), Color(hex: "1E2538")]
        case .survive: return [BrandColors.navy, BrandColors.navyElevated]
        }
    }

    private var classicLearnScrollView: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                WorldStepStrip(
                    titles: LearnTab.allCases.map(\.title),
                    currentIndex: viewModel.selectedTab.rawValue
                ) { index in
                    if let tab = LearnTab(rawValue: index) {
                        soundManager.play(.tap)
                        viewModel.selectedTab = tab
                    }
                }

                currentTabContent
                    .id(viewModel.selectedTab)
                    .transition(AnimationPresets.screenTransition(reduceMotion: reduceMotion))
            }
            .padding(20)
            .frame(maxWidth: 880)
            .frame(maxWidth: .infinity)
            .animation(
                MotionManager.animation(AnimationPresets.editorialEaseOut, reduceMotion: reduceMotion),
                value: viewModel.selectedTab
            )
        }
    }

    @ViewBuilder
    private var currentTabContent: some View {
        switch viewModel.selectedTab {
        case .overview:
            overviewTab
        case .lessons:
            lessonsTab
        case .concepts:
            conceptsTab
        case .scamSafety:
            scamSafetyTab
        case .reflection:
            reflectionTab
        }
    }

    private var overviewTab: some View {
        VStack(alignment: .leading, spacing: 20) {
            CategoryLabel("LEARN • KNOWLEDGE ENGINE", systemImage: "book.pages.fill")

            Text("Don't just make decisions. Understand them.")
                .moneyverseTypography(.worldHeadline)
                .foregroundStyle(SemanticColors.textPrimary)

            ElevatedCard {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Learning Progress")
                            .moneyverseTypography(.sectionHeading)
                            .foregroundStyle(SemanticColors.textPrimary)
                        Spacer()
                        Text("\(viewModel.completedLessonsCount)/\(viewModel.allLessons.count)")
                            .moneyverseTypography(.currencyLineItem)
                            .foregroundStyle(SemanticColors.accent)
                    }
                    LinearProgressBar(
                        progress: viewModel.learningProgressFraction,
                        label: "Lesson completion progress"
                    )
                }
            }

            if !viewModel.recommendations.isEmpty {
                SectionHeader("Recommended For You", eyebrow: "Evidence-Based")
                ForEach(viewModel.recommendations.prefix(3)) { rec in
                    StandardCard(padding: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(rec.title)
                                    .moneyverseTypography(.cardTitle)
                                    .foregroundStyle(SemanticColors.textPrimary)
                                Spacer()
                                IconButton(
                                    systemImage: "xmark",
                                    accessibilityLabel: "Dismiss recommendation"
                                ) {
                                    soundManager.play(.tap)
                                    viewModel.dismissRecommendation(rec)
                                }
                            }
                            Text(rec.reason)
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textSecondary)

                            if let lesson = LessonLibrary.lesson(withID: rec.lessonID) {
                                SecondaryButton("Read Lesson (\(lesson.duration.rawValue))", systemImage: "book.fill") {
                                    soundManager.play(.tap)
                                    viewModel.openLesson(lesson)
                                }
                            }
                        }
                    }
                }
            }

            if !viewModel.contextualFeedbacks.isEmpty {
                SectionHeader("Recent Decision Feedback", eyebrow: "From Module 4 History")
                ForEach(viewModel.contextualFeedbacks) { fb in
                    InsightCard(
                        category: fb.category.rawValue,
                        title: fb.headline,
                        explanation: "\(fb.tradeOffNote) \(fb.keyTakeaway)",
                        sentiment: fb.category == .riskyDecision || fb.category == .missedEvidence ? .risk : .positive
                    )
                }
            }
        }
    }

    private var lessonsTab: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader("Scenario-Linked Lessons", eyebrow: "\(viewModel.completedLessonsCount) Completed")

            ForEach(viewModel.allLessons) { lesson in
                let status = viewModel.status(for: lesson)
                Button {
                    soundManager.play(.tap)
                    viewModel.openLesson(lesson)
                } label: {
                    StandardCard(padding: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                CategoryLabel("\(lesson.world.title) • \(lesson.duration.rawValue)")
                                Spacer()
                                StatusBadge(
                                    status.rawValue,
                                    tone: (status == .completed || status == .revisited) ? .positive : (status == .inProgress ? .warning : .neutral)
                                )
                            }
                            Text(lesson.title)
                                .moneyverseTypography(.cardTitle)
                                .foregroundStyle(SemanticColors.textPrimary)
                            Text(lesson.shortExplanation)
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textSecondary)
                                .lineLimit(2)
                        }
                    }
                }
                .buttonStyle(PressFeedbackButtonStyle())
            }
        }
    }

    private var conceptsTab: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader("Financial Concept Library", eyebrow: "Offline Reference")

            TextField("Search concepts (e.g. Inflation, UPI, Net Worth)", text: $viewModel.conceptSearchQuery)
                .textFieldStyle(.roundedBorder)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    categoryChip(title: "All", isSelected: viewModel.selectedConceptCategory == nil) {
                        viewModel.selectedConceptCategory = nil
                    }
                    ForEach(ConceptCategory.allCases) { category in
                        categoryChip(title: category.rawValue, isSelected: viewModel.selectedConceptCategory == category) {
                            viewModel.selectedConceptCategory = category
                        }
                    }
                }
            }

            if viewModel.filteredConcepts.isEmpty {
                InformationCard(
                    title: "No Matching Concepts",
                    message: "Try a broader keyword or clear the selected category filter."
                )
            } else {
                ForEach(viewModel.filteredConcepts) { concept in
                    Button {
                        soundManager.play(.tap)
                        viewModel.openConcept(concept)
                    } label: {
                        StandardCard(padding: 14) {
                            VStack(alignment: .leading, spacing: 6) {
                                CategoryLabel(concept.category.rawValue, systemImage: concept.category.systemImage)
                                Text(concept.name)
                                    .moneyverseTypography(.cardTitle)
                                    .foregroundStyle(SemanticColors.textPrimary)
                                Text(concept.simpleDefinition)
                                    .moneyverseTypography(.bodySecondary)
                                    .foregroundStyle(SemanticColors.textSecondary)
                            }
                        }
                    }
                    .buttonStyle(PressFeedbackButtonStyle())
                }
            }
        }
    }

    private var scamSafetyTab: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader("Scam Education", eyebrow: "Reinforces DETECT")

            InformationCard(
                title: "India Cybercrime Reporting",
                message: "If financial cyber fraud occurs in real life, contact your bank immediately and report via India's National Cybercrime Helpline: 1930.",
                systemImage: "phone.badge.checkmark",
                badgeText: "Safety Guide"
            )

            ForEach(viewModel.scamEntries) { entry in
                ElevatedCard {
                    VStack(alignment: .leading, spacing: 10) {
                        RiskBadge(entry.scamType)
                        Text(entry.title)
                            .moneyverseTypography(.cardTitle)
                            .foregroundStyle(SemanticColors.textPrimary)
                        Text("Manipulation: \(entry.manipulationTactic)")
                            .moneyverseTypography(.bodySecondary)
                            .foregroundStyle(SemanticColors.textSecondary)
                        Text("Safe Response: \(entry.safeResponse)")
                            .moneyverseTypography(.bodySecondary)
                            .foregroundStyle(SemanticColors.positive)
                    }
                }
            }
        }
    }

    private var reflectionTab: some View {
        let summary = viewModel.reflectionSummary
        return VStack(alignment: .leading, spacing: 18) {
            SectionHeader("Personalized Reflection", eyebrow: "\(summary.totalDecisionsAnalysed) Decision(s) Analysed")

            if !summary.hasSufficientData {
                InformationCard(
                    title: "Building Your Profile",
                    message: summary.primaryLearningOpportunity,
                    badgeText: "More Data Needed"
                )
            } else {
                ElevatedCard {
                    VStack(alignment: .leading, spacing: 10) {
                        if let strongest = summary.strongestArea {
                            AccessibleFinancialRow(title: "Strongest Area", value: strongest, sentiment: .positive)
                        }
                        if let world = summary.mostFrequentWorld {
                            AccessibleFinancialRow(title: "Most Active World", value: world.title)
                        }
                    }
                }

                ForEach(summary.patterns) { pattern in
                    InsightCard(
                        category: "\(pattern.observedCount) Observation(s)",
                        title: pattern.title,
                        explanation: pattern.explanation,
                        sentiment: pattern.isPositive ? .positive : .neutral
                    )
                }

                InsightCard(
                    category: "Next Learning Opportunity",
                    title: summary.primaryLearningOpportunity,
                    explanation: summary.practicalTakeaway,
                    sentiment: .neutral
                )
            }
        }
    }

    private func categoryChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(FontStyles.navigationLabel)
                .foregroundStyle(isSelected ? SemanticColors.onGold : SemanticColors.textPrimary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(isSelected ? SemanticColors.accent : SemanticColors.surface)
                .overlay(
                    Capsule()
                        .stroke(isSelected ? SemanticColors.accent : SemanticColors.border, lineWidth: 1)
                )
                .clipShape(Capsule())
        }
        .buttonStyle(PressFeedbackButtonStyle())
    }
}

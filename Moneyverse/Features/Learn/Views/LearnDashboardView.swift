import SwiftUI

/// Central dashboard for Module 9 — LEARN: personalized lessons, concept library,
/// scam safety education, contextual feedback, and evidence-based reflection.
public struct LearnDashboardView: View {
    @State private var viewModel: LearnViewModel
    private let soundManager: SoundManager
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(coordinator: AppCoordinator) {
        let vm = LearnViewModel(financialStateService: coordinator.financialStateService)
        self._viewModel = State(initialValue: vm)
        self.soundManager = coordinator.dependencies.soundManager
    }

    public var body: some View {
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
        .moneyverseBackground(.dashboard)
        .navigationTitle("LEARN")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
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

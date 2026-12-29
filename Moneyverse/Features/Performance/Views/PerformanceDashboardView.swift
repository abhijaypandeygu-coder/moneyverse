import SwiftUI

/// Module 10 Performance Dashboard, Score Breakdowns, Achievement Gallery,
/// Progress Tracking, and Final Evaluation Report.
public struct PerformanceDashboardView: View {
    @State private var viewModel: PerformanceViewModel
    private let soundManager: SoundManager
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(coordinator: AppCoordinator) {
        let vm = PerformanceViewModel(financialStateService: coordinator.financialStateService)
        self._viewModel = State(initialValue: vm)
        self.soundManager = coordinator.dependencies.soundManager
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                WorldStepStrip(
                    titles: PerformanceTab.allCases.map(\.title),
                    currentIndex: viewModel.selectedTab.rawValue
                ) { index in
                    if let tab = PerformanceTab(rawValue: index) {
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
        .navigationTitle("PERFORMANCE")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .onAppear {
            viewModel.refresh()
        }
    }

    @ViewBuilder
    private var currentTabContent: some View {
        switch viewModel.selectedTab {
        case .overview:
            overviewTab
        case .scores:
            scoresTab
        case .achievements:
            achievementsTab
        case .progress:
            progressTab
        case .finalReport:
            finalReportTab
        }
    }

    private var overviewTab: some View {
        VStack(alignment: .leading, spacing: 20) {
            CategoryLabel("PERFORMANCE INTELLIGENCE", systemImage: "chart.bar.doc.horizontal.fill")

            Text("Your financial journey, measured.")
                .moneyverseTypography(.worldHeadline)
                .foregroundStyle(SemanticColors.textPrimary)

            overallIndexCard

            VStack(spacing: 12) {
                scoreSummaryCard(viewModel.report.stability)
                scoreSummaryCard(viewModel.report.awareness)
                scoreSummaryCard(viewModel.report.planning)
            }

            PrimaryButton("View Full Evaluation Report", systemImage: "doc.text.magnifyingglass") {
                soundManager.play(.confirm)
                viewModel.selectedTab = .finalReport
            }
        }
    }

    private var overallIndexCard: some View {
        ElevatedCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    CategoryLabel("Overall Performance Index", systemImage: "sparkles")
                    Spacer()
                    StatusBadge(
                        viewModel.report.isComplete ? "Complete" : "In Progress",
                        tone: viewModel.report.isComplete ? .positive : .informational
                    )
                }

                if let index = viewModel.report.overallIndex {
                    Text("\(index)/100")
                        .moneyverseTypography(.balanceLarge)
                        .foregroundStyle(SemanticColors.textPrimary)
                    Text("35% Stability • 30% Awareness • 35% Planning (simulation metric)")
                        .moneyverseTypography(.caption)
                        .foregroundStyle(SemanticColors.textSecondary)
                } else {
                    Text("Evaluation Incomplete")
                        .moneyverseTypography(.screenHeading)
                        .foregroundStyle(SemanticColors.textPrimary)
                    Text("Awaiting: \(viewModel.report.missingDimensions.joined(separator: ", ")). Missing scores are never treated as zero.")
                        .moneyverseTypography(.bodySecondary)
                        .foregroundStyle(SemanticColors.textSecondary)
                }
            }
        }
    }

    private func scoreSummaryCard(_ evaluated: EvaluatedScore) -> some View {
        Button {
            soundManager.play(.tap)
            viewModel.selectedTab = .scores
        } label: {
            StandardCard(padding: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(evaluated.title)
                            .moneyverseTypography(.cardTitle)
                            .foregroundStyle(SemanticColors.textPrimary)
                        Text(evaluated.unavailableReason ?? evaluated.summaryExplanation)
                            .moneyverseTypography(.caption)
                            .foregroundStyle(SemanticColors.textSecondary)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer()
                    if let score = evaluated.score {
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("\(score)/100")
                                .moneyverseTypography(.currencyBalance)
                                .foregroundStyle(SemanticColors.accent)
                            StatusBadge(evaluated.classification, tone: score >= 75 ? .positive : .warning)
                        }
                    } else {
                        StatusBadge("Pending", tone: .neutral)
                    }
                }
            }
        }
        .buttonStyle(PressFeedbackButtonStyle())
    }

    private var scoresTab: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Score Breakdowns", eyebrow: "Transparent & Evidence-Based")
            detailedScoreSection(viewModel.report.stability)
            detailedScoreSection(viewModel.report.awareness)
            detailedScoreSection(viewModel.report.planning)
        }
    }

    private func detailedScoreSection(_ evaluated: EvaluatedScore) -> some View {
        ElevatedCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(evaluated.title)
                        .moneyverseTypography(.sectionHeading)
                        .foregroundStyle(SemanticColors.textPrimary)
                    Spacer()
                    Text(evaluated.score.map { "\($0)/100" } ?? "Unavailable")
                        .moneyverseTypography(.currencyLineItem)
                        .foregroundStyle(SemanticColors.accent)
                }

                Text(evaluated.unavailableReason ?? evaluated.summaryExplanation)
                    .moneyverseTypography(.bodySecondary)
                    .foregroundStyle(SemanticColors.textSecondary)

                ForEach(evaluated.indicators) { indicator in
                    Divider().overlay(SemanticColors.divider)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(indicator.weightPercent > 0 ? "\(indicator.title) (\(indicator.weightPercent)%)" : indicator.title)
                                .moneyverseTypography(.cardTitle)
                                .foregroundStyle(SemanticColors.textPrimary)
                            Spacer()
                            Text(indicator.score.map { "\($0)/100" } ?? "Pending")
                                .moneyverseTypography(.caption)
                                .foregroundStyle(SemanticColors.textSecondary)
                        }
                        Text(indicator.explanation)
                            .moneyverseTypography(.caption)
                            .foregroundStyle(SemanticColors.textSecondary)
                    }
                }
            }
        }
    }

    private var achievementsTab: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(
                "Achievements",
                eyebrow: "\(viewModel.report.unlockedAchievementsCount) of \(viewModel.report.totalAchievementsCount) Unlocked"
            )

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    filterChip(title: "All", isSelected: viewModel.selectedAchievementCategory == nil) {
                        viewModel.selectedAchievementCategory = nil
                    }
                    ForEach(AchievementCategory.allCases) { category in
                        filterChip(title: category.rawValue, isSelected: viewModel.selectedAchievementCategory == category) {
                            viewModel.selectedAchievementCategory = category
                        }
                    }
                }
            }

            ForEach(viewModel.filteredAchievements) { state in
                StandardCard(
                    padding: 16,
                    borderColor: state.status == .unlocked ? SemanticColors.accent.opacity(0.6) : SemanticColors.border
                ) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 12) {
                            Image(systemName: state.definition.systemImage)
                                .font(.title2)
                                .foregroundStyle(state.status == .unlocked ? SemanticColors.accent : SemanticColors.textTertiary)
                                .accessibilityHidden(true)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(state.definition.title)
                                    .moneyverseTypography(.cardTitle)
                                    .foregroundStyle(SemanticColors.textPrimary)
                                Text(state.definition.description)
                                    .moneyverseTypography(.caption)
                                    .foregroundStyle(SemanticColors.textSecondary)
                            }
                            Spacer()
                            StatusBadge(
                                state.status.rawValue,
                                tone: state.status == .unlocked ? .positive : (state.status == .inProgress ? .warning : .neutral)
                            )
                        }

                        if state.status != .unlocked {
                            LinearProgressBar(progress: state.progressFraction, label: state.definition.title)
                        }
                    }
                }
            }
        }
    }

    private var progressTab: some View {
        VStack(alignment: .leading, spacing: 18) {
            SectionHeader("Module Progress", eyebrow: "Live Completion")

            ForEach(viewModel.report.moduleProgress) { module in
                StandardCard(padding: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            CategoryLabel(module.title, systemImage: module.systemImage)
                            Spacer()
                            StatusBadge(
                                module.status.rawValue,
                                tone: module.status == .completed ? .positive : (module.status == .inProgress ? .warning : .neutral)
                            )
                        }
                        LinearProgressBar(progress: module.completionFraction, label: "\(module.title) progress")
                        Text("\(module.completedCount) of \(module.totalCount) completed")
                            .moneyverseTypography(.caption)
                            .foregroundStyle(SemanticColors.textSecondary)
                    }
                }
            }

            SectionHeader("Milestone History", eyebrow: "Chronological")
            if viewModel.milestoneEvents.isEmpty {
                InformationCard(
                    title: "No Milestones Unlocked Yet",
                    message: "Complete scenarios, investigations, and lessons to record milestones here."
                )
            } else {
                ForEach(viewModel.milestoneEvents) { event in
                    StandardCard(padding: 14) {
                        VStack(alignment: .leading, spacing: 4) {
                            CategoryLabel(event.relatedModule)
                            Text(event.title)
                                .moneyverseTypography(.cardTitle)
                                .foregroundStyle(SemanticColors.textPrimary)
                            Text(event.description)
                                .moneyverseTypography(.caption)
                                .foregroundStyle(SemanticColors.textSecondary)
                        }
                    }
                }
            }
        }
    }

    private var finalReportTab: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Final Evaluation Report", eyebrow: "MONEYVERSE Summary")

            overallIndexCard

            if !viewModel.report.strengths.isEmpty {
                SectionHeader("Demonstrated Strengths")
                ForEach(viewModel.report.strengths) { item in
                    InsightCard(
                        category: item.sourceModule,
                        title: item.title,
                        explanation: item.detail,
                        sentiment: .positive
                    )
                }
            }

            if !viewModel.report.improvements.isEmpty {
                SectionHeader("Areas for Improvement")
                ForEach(viewModel.report.improvements) { item in
                    InsightCard(
                        category: item.sourceModule,
                        title: item.title,
                        explanation: item.detail,
                        sentiment: .neutral
                    )
                }
            }

            if !viewModel.report.recommendedNextSteps.isEmpty {
                StandardCard {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader("Recommended Next Steps")
                        ForEach(viewModel.report.recommendedNextSteps, id: \.self) { step in
                            Text("• \(step)")
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textPrimary)
                        }
                    }
                }
            }

            InsightCard(
                category: "Final Reflection",
                title: "Your decisions created the journey.",
                explanation: viewModel.report.reflectionStatement,
                sentiment: .positive
            )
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

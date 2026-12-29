import SwiftUI

/// Main MONEYVERSE Financial Command Centre dashboard.
///
/// Organized into clear editorial bands with staggered entrance animations,
/// numeric transitions, Light/Dark quick toggle, and subtle sound/haptic feedback.
public struct DashboardView: View {
    @State private var viewModel: DashboardViewModel
    private let soundManager: SoundManager
    @Environment(\.colorScheme) private var colorScheme

    public init(coordinator: AppCoordinator) {
        let vm = DashboardViewModel(
            store: coordinator.financialStore,
            coordinator: coordinator
        )
        self._viewModel = State(initialValue: vm)
        self.soundManager = coordinator.dependencies.soundManager
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                if let errorMessage = viewModel.persistenceErrorMessage {
                    errorBanner(message: errorMessage)
                }

                DashboardHeaderView(
                    profile: viewModel.profile,
                    onOpenProfile: {
                        soundManager.play(.tap)
                        viewModel.openPersonalBudget()
                    },
                    onOpenSettings: {
                        soundManager.play(.tap)
                        viewModel.openSettings()
                    }
                )
                .moneyverseAppear(delay: 0.00)

                // Band 1: Financial Snapshot
                VStack(alignment: .leading, spacing: 14) {
                    CashBalanceCard(summary: viewModel.summary)
                        .moneyverseShimmer(duration: 4.6, opacity: 0.14)
                    NetWorthCard(summary: viewModel.summary)
                        .moneyverseOrbitBorder(duration: 14.0, opacity: 0.24)
                    SavingsDebtOverview(summary: viewModel.summary)
                }
                .moneyverseAppear(delay: 0.05)

                // Band 2: Quick Actions (2x2 Grid right above the fold)
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader("Quick Access", eyebrow: "Your Financial Toolkit")

                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 12),
                            GridItem(.flexible(), spacing: 12)
                        ],
                        spacing: 12
                    ) {
                        quickTile(
                            title: "MY BUDGET",
                            subtitle: "Budget & Expenses",
                            icon: "wallet.pass.fill",
                            tint: BrandColors.gold
                        ) {
                            soundManager.play(.confirm)
                            viewModel.openPersonalBudget()
                        }

                        quickTile(
                            title: "LEARN",
                            subtitle: "Reels & Audio",
                            icon: "play.rectangle.fill",
                            tint: BrandColors.positiveGreen
                        ) {
                            soundManager.play(.confirm)
                            viewModel.openLearn()
                        }

                        quickTile(
                            title: "STORIES",
                            subtitle: "Branching Narratives",
                            icon: "text.book.closed.fill",
                            tint: BrandColors.riskCoral
                        ) {
                            soundManager.play(.confirm)
                            viewModel.openStories()
                        }

                        quickTile(
                            title: "FINAL REPORT",
                            subtitle: "Charts & Reflection",
                            icon: "doc.richtext.fill",
                            tint: Color(hex: "6B9BD1")
                        ) {
                            soundManager.play(.confirm)
                            viewModel.openFinalReport()
                        }
                    }
                }
                .moneyverseAppear(delay: 0.10)

                // Band 3: 3 Interconnected Worlds (DETECT · GROW · RIPPLE)
                WorldNavigationSection(
                    worldProgress: viewModel.profile.worldProgress,
                    onSelectWorld: { world in
                        soundManager.play(.confirm)
                        viewModel.openWorld(world)
                    }
                )
                .moneyverseAppear(delay: 0.15)

                // Band 4: Stability & Journey Progress
                VStack(alignment: .leading, spacing: 14) {
                    StabilityOverviewCard(stability: viewModel.stability) {
                        soundManager.play(.tap)
                        viewModel.isShowingStabilityExplanation = true
                    }
                    JourneyProgressView(progress: viewModel.journeyProgress)
                }
                .moneyverseAppear(delay: 0.20)

                // Band 5: Performance, Daily Prompt, Goals & Insights
                VStack(alignment: .leading, spacing: 18) {
                    WorldNavigationCard(
                        route: .performance,
                        statusText: "Scores, Badges & Evaluation"
                    ) {
                        soundManager.play(.confirm)
                        viewModel.openPerformance()
                    }

                    DecisionOfTheDayCard(
                        decision: viewModel.dailyDecision,
                        onExplore: {
                            soundManager.play(.ripple)
                            viewModel.openDailyDecisionWorld()
                        }
                    )

                    GoalsOverviewView(
                        goals: viewModel.topGoals,
                        completedMilestonesCount: viewModel.completedMilestonesCount,
                        totalMilestonesCount: viewModel.profile.milestones.count,
                        onSelectGoal: { goal in
                            soundManager.play(.tap)
                            viewModel.openGoalDetail(goal)
                        },
                        onViewAll: {
                            soundManager.play(.tap)
                            viewModel.openGoals()
                        }
                    )

                    InsightsEntryView(
                        insights: viewModel.recentInsights,
                        onOpenInsights: {
                            soundManager.play(.tap)
                            viewModel.openInsights()
                        }
                    )
                }
                .moneyverseAppear(delay: 0.24)
            }
            .padding(20)
            .frame(maxWidth: 960)
            .frame(maxWidth: .infinity)
        }
        .moneyverseBackground(.dashboard)
        .navigationTitle("MONEYVERSE")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            ToolbarItem(placement: .automatic) {
                NavigationActionButton(
                    colorScheme == .dark ? "Light" : "Dark",
                    systemImage: colorScheme == .dark ? "sun.max.fill" : "moon.fill"
                ) {
                    soundManager.play(.tap)
                    viewModel.toggleAppearance(currentColorScheme: colorScheme)
                }
            }
        }
        .sheet(isPresented: $viewModel.isShowingStabilityExplanation) {
            StabilityExplanationSheet(stability: viewModel.stability)
        }
    }

    private func quickTile(
        title: String,
        subtitle: String,
        icon: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            ElevatedCard(padding: 16) {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(tint.opacity(0.16))
                            .frame(width: 44, height: 44)
                        Image(systemName: icon)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(tint)
                            .moneyverseBreathing(minScale: 0.94, maxScale: 1.07, duration: 2.8)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .moneyverseTypography(.cardTitle)
                            .foregroundStyle(SemanticColors.textPrimary)
                            .lineLimit(1)
                        Text(subtitle)
                            .font(FontStyles.caption)
                            .foregroundStyle(SemanticColors.textSecondary)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(SemanticColors.textTertiary)
                }
            }
        }
        .buttonStyle(PressFeedbackButtonStyle())
    }

    private func errorBanner(message: String) -> some View {
        StandardCard(borderColor: SemanticColors.negative.opacity(0.6)) {
            HStack(alignment: .top, spacing: 12) {
                RiskBadge("Storage Notice")
                Text(message)
                    .moneyverseTypography(.bodySecondary)
                    .foregroundStyle(SemanticColors.textPrimary)
                Spacer()
                TertiaryButton("Dismiss") {
                    soundManager.play(.tap)
                    viewModel.dismissError()
                }
            }
        }
    }
}

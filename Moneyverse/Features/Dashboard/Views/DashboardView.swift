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
            VStack(alignment: .leading, spacing: 26) {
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

                // Band 1: Financial Position
                VStack(alignment: .leading, spacing: 14) {
                    CashBalanceCard(summary: viewModel.summary)
                        .moneyverseShimmer(duration: 4.6, opacity: 0.14)
                    NetWorthCard(summary: viewModel.summary)
                        .moneyverseOrbitBorder(duration: 14.0, opacity: 0.24)
                    SavingsDebtOverview(summary: viewModel.summary)
                }
                .moneyverseAppear(delay: 0.06)

                // Band 2: Stability & Journey Progress
                VStack(alignment: .leading, spacing: 14) {
                    StabilityOverviewCard(stability: viewModel.stability) {
                        soundManager.play(.tap)
                        viewModel.isShowingStabilityExplanation = true
                    }
                    JourneyProgressView(progress: viewModel.journeyProgress)
                }
                .moneyverseAppear(delay: 0.12)

                // Band 3: Worlds (Primary Navigation)
                WorldNavigationSection(
                    worldProgress: viewModel.profile.worldProgress,
                    onSelectWorld: { world in
                        soundManager.play(.confirm)
                        viewModel.openWorld(world)
                    }
                )
                .moneyverseAppear(delay: 0.18)

                // Band 3.5: LEARN & PERFORMANCE Hubs
                VStack(spacing: 12) {
                    WorldNavigationCard(
                        route: .learn,
                        statusText: "Knowledge & Reflection"
                    ) {
                        soundManager.play(.confirm)
                        viewModel.openLearn()
                    }

                    WorldNavigationCard(
                        route: .performance,
                        statusText: "Scores, Badges & Report"
                    ) {
                        soundManager.play(.confirm)
                        viewModel.openPerformance()
                    }

                    WorldNavigationCard(
                        route: .scenarioHub,
                        statusText: "Branching Narratives"
                    ) {
                        soundManager.play(.confirm)
                        viewModel.openStories()
                    }

                    WorldNavigationCard(
                        route: .finalReport,
                        statusText: "Summary, Charts & Reflection"
                    ) {
                        soundManager.play(.confirm)
                        viewModel.openFinalReport()
                    }

                    WorldNavigationCard(
                        route: .personalBudget,
                        statusText: "Add Your Own Budget & Expenses"
                    ) {
                        soundManager.play(.confirm)
                        viewModel.openPersonalBudget()
                    }
                }
                .moneyverseAppear(delay: 0.21)

                // Band 4: Daily Prompt, Goals & Insights
                VStack(alignment: .leading, spacing: 20) {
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

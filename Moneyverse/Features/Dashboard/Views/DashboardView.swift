import SwiftUI

/// Main MONEYVERSE Financial Command Centre dashboard.
///
/// Driven entirely by `DashboardViewModel` and the shared `FinancialSimulationStore`.
public struct DashboardView: View {
    @State private var viewModel: DashboardViewModel
    @Environment(\.colorScheme) private var colorScheme

    public init(coordinator: AppCoordinator) {
        let vm = DashboardViewModel(
            store: coordinator.financialStore,
            coordinator: coordinator
        )
        self._viewModel = State(initialValue: vm)
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                if let errorMessage = viewModel.persistenceErrorMessage {
                    errorBanner(message: errorMessage)
                }

                DashboardHeaderView(
                    profile: viewModel.profile,
                    onOpenProfile: viewModel.openProfile,
                    onOpenSettings: viewModel.openSettings
                )

                CashBalanceCard(summary: viewModel.summary)

                NetWorthCard(summary: viewModel.summary)

                SavingsDebtOverview(summary: viewModel.summary)

                StabilityOverviewCard(stability: viewModel.stability) {
                    viewModel.isShowingStabilityExplanation = true
                }

                JourneyProgressView(progress: viewModel.journeyProgress)

                GoalsOverviewView(
                    goals: viewModel.topGoals,
                    completedMilestonesCount: viewModel.completedMilestonesCount,
                    totalMilestonesCount: viewModel.profile.milestones.count,
                    onSelectGoal: viewModel.openGoalDetail,
                    onViewAll: viewModel.openGoals
                )

                WorldNavigationSection(
                    worldProgress: viewModel.profile.worldProgress,
                    onSelectWorld: viewModel.openWorld
                )

                DecisionOfTheDayCard(
                    decision: viewModel.dailyDecision,
                    onExplore: viewModel.openDailyDecisionWorld
                )

                InsightsEntryView(
                    insights: viewModel.recentInsights,
                    onOpenInsights: viewModel.openInsights
                )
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
                    viewModel.dismissError()
                }
            }
        }
    }
}

import SwiftUI

/// Centralized route-to-view resolver for `NavigationStack`.
///
/// Future world modules plug in here without introducing direct view-to-view
/// navigation dependencies.
public struct NavigationDestinationView: View {
    private let route: AppRoute
    @Bindable private var coordinator: AppCoordinator

    public init(route: AppRoute, coordinator: AppCoordinator) {
        self.route = route
        self.coordinator = coordinator
    }

    @ViewBuilder
    public var body: some View {
        switch route {
        case .worldSurvive:
            PersonalBudgetView(coordinator: coordinator)

        case .worldDetect:
            DetectWorldView(coordinator: coordinator)

        case .worldGrow:
            GrowWorldView(coordinator: coordinator)

        case .worldRipple:
            RippleWorldView(coordinator: coordinator)

        case .financialProfile:
            FinancialProfileView(store: coordinator.financialStore)

        case .insights:
            InsightsView(
                insights: coordinator.financialStore.profile.insights,
                stability: coordinator.financialStore.stability
            )

        case .settings:
            SettingsView(coordinator: coordinator)

        case .goals:
            GoalsListView(
                goals: coordinator.financialStore.profile.goals,
                milestones: coordinator.financialStore.profile.milestones
            ) { goal in
                coordinator.openRoute(.goalDetail(goal.id))
            }

        case .goalDetail(let goalID):
            let matchedGoal = coordinator.financialStore.profile.goals.first { $0.id == goalID }
            GoalDetailView(goal: matchedGoal) { world in
                coordinator.openRoute(world.route)
            }

        case .learn:
            LearnDashboardView(coordinator: coordinator)

        case .performance:
            PerformanceDashboardView(coordinator: coordinator)

        case .scenarioHub:
            ScenarioHubView(coordinator: coordinator)

        case .finalReport:
            FinalReportView(coordinator: coordinator)

        case .personalBudget:
            PersonalBudgetView(coordinator: coordinator)

        case .designSystemPreview:
            DesignSystemPreviewView(appearanceManager: coordinator.dependencies.appearanceManager)

        case .dashboard:
            DashboardView(coordinator: coordinator)

        case .welcome, .onboarding:
            EmptyView()
        }
    }
}

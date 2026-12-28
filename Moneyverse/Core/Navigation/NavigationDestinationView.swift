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
        case .worldSurvive, .worldDetect, .worldGrow, .worldRipple:
            WorldPlaceholderView(route: route) {
                coordinator.returnToDashboard()
            }

        case .designSystemPreview:
            DesignSystemPreviewView(appearanceManager: coordinator.dependencies.appearanceManager)

        case .dashboard:
            DashboardPlaceholderView(coordinator: coordinator)

        case .welcome, .onboarding:
            EmptyView()
        }
    }
}

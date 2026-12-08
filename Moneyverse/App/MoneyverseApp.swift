import SwiftUI

/// Entry point for MONEYVERSE.
///
/// Keeps root lifecycle wiring minimal and delegates all routing, session,
/// and state-transition decisions to `AppCoordinator`.
@main
public struct MoneyverseApp: App {
    @State private var coordinator: AppCoordinator

    public init() {
        let dependencies = AppDependencies.makeDefault()
        self._coordinator = State(initialValue: AppCoordinator(dependencies: dependencies))
    }

    public var body: some Scene {
        WindowGroup {
            RootCoordinatorView(coordinator: coordinator)
        }
    }
}

/// Renders the active root experience (`welcome`, `onboarding`, or `dashboard`)
/// based on `AppCoordinator.appState`.
struct RootCoordinatorView: View {
    @Bindable var coordinator: AppCoordinator
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            switch coordinator.appState {
            case .welcome:
                WelcomeView(
                    viewModel: WelcomeViewModel(
                        onEnterUniverse: {
                            coordinator.enterUniverse()
                        }
                    )
                )
                .transition(.opacity)

            case .onboarding:
                OnboardingView(
                    viewModel: OnboardingViewModel(
                        storage: coordinator.onboardingStorage,
                        onComplete: {
                            coordinator.completeOnboarding()
                        }
                    )
                )
                .transition(.opacity)

            case .dashboard:
                NavigationStack(path: Bindable(coordinator.navigationManager).routes) {
                    DashboardPlaceholderView(coordinator: coordinator)
                        .navigationDestination(for: AppRoute.self) { route in
                            NavigationDestinationView(route: route, coordinator: coordinator)
                        }
                }
                .transition(.opacity)
            }
        }
        .animation(
            AppAnimations.respectingReduceMotion(AppAnimations.editorialEaseOut, reduceMotion: reduceMotion),
            value: coordinator.appState
        )
    }
}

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
/// based on `AppCoordinator.appState` and applies the persisted appearance mode.
struct RootCoordinatorView: View {
    @Bindable var coordinator: AppCoordinator
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            switch coordinator.appState {
            case .welcome:
                JourneyIntroCardView(
                    existingIdentity: coordinator.localIdentity,
                    soundManager: coordinator.dependencies.soundManager,
                    languageManager: coordinator.dependencies.languageManager
                ) { identity in
                    coordinator.saveLocalIdentity(identity)
                    coordinator.enterUniverse()
                }
                .transition(AnimationPresets.screenTransition(reduceMotion: reduceMotion))

            case .onboarding:
                OnboardingView(
                    viewModel: OnboardingViewModel(
                        storage: coordinator.onboardingStorage,
                        onComplete: {
                            coordinator.completeOnboarding()
                        }
                    )
                )
                .transition(AnimationPresets.screenTransition(reduceMotion: reduceMotion))

            case .dashboard:
                NavigationStack(path: Bindable(coordinator.navigationManager).routes) {
                    DashboardView(coordinator: coordinator)
                        .navigationDestination(for: AppRoute.self) { route in
                            NavigationDestinationView(route: route, coordinator: coordinator)
                        }
                }
                .transition(AnimationPresets.screenTransition(reduceMotion: reduceMotion))
            }
        }
        .moneyverseTheme(coordinator.dependencies.appearanceManager)
        .environment(\.layoutDirection, coordinator.dependencies.languageManager.selectedLanguage.layoutDirection)
        .id(coordinator.dependencies.languageManager.selectedLanguage)
        .animation(
            MotionManager.animation(AnimationPresets.editorialEaseOut, reduceMotion: reduceMotion),
            value: coordinator.appState
        )
    }
}

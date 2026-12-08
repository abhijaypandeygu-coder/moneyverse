import Foundation
import Observation

/// Manages centralized push navigation state for `NavigationStack`.
///
/// Exposes a typed `[AppRoute]` stack so navigation transitions are deterministic,
/// guard against invalid states, and remain directly testable in unit tests.
@MainActor
@Observable
public final class NavigationManager {
    public var routes: [AppRoute] = []

    public init(initialRoutes: [AppRoute] = []) {
        self.routes = initialRoutes.filter(\.isPushable)
    }

    public var currentRoute: AppRoute? {
        routes.last
    }

    public var canGoBack: Bool {
        !routes.isEmpty
    }

    /// Pushes a valid world route onto the navigation stack.
    ///
    /// Rejects non-pushable root routes (`welcome`, `onboarding`, `dashboard`)
    /// and prevents pushing the same route twice consecutively.
    @discardableResult
    public func push(_ route: AppRoute) -> Bool {
        guard route.isPushable else {
            return false
        }
        guard routes.last != route else {
            return false
        }
        routes.append(route)
        return true
    }

    /// Pops the top-most route from the stack.
    @discardableResult
    public func pop() -> AppRoute? {
        guard !routes.isEmpty else {
            return nil
        }
        return routes.removeLast()
    }

    /// Clears all pushed world routes, returning to the dashboard root.
    public func returnToDashboard() {
        routes.removeAll()
    }

    /// Resets the navigation stack completely (for example, on simulation restart or app reset).
    public func reset() {
        routes.removeAll()
    }
}

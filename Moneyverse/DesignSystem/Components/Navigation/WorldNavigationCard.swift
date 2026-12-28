import SwiftUI

/// Navigation card tailored for entering one of MONEYVERSE's four worlds.
public struct WorldNavigationCard: View {
    private let route: AppRoute
    private let statusText: String
    private let progress: Double?
    private let action: () -> Void

    public init(
        route: AppRoute,
        statusText: String = "Integration Placeholder",
        progress: Double? = nil,
        action: @escaping () -> Void
    ) {
        self.route = route
        self.statusText = statusText
        self.progress = progress
        self.action = action
    }

    public var body: some View {
        WorldCard(
            title: route.title,
            subtitle: route.subtitle,
            systemImage: route.systemImage,
            statusText: statusText,
            progress: progress,
            action: action
        )
    }
}

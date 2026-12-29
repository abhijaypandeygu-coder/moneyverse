import SwiftUI

/// Grid of the four interconnected MONEYVERSE world navigation cards.
public struct WorldNavigationSection: View {
    private let worldProgress: [WorldProgress]
    private let onSelectWorld: (WorldIdentifier) -> Void

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    public init(
        worldProgress: [WorldProgress],
        onSelectWorld: @escaping (WorldIdentifier) -> Void
    ) {
        self.worldProgress = worldProgress
        self.onSelectWorld = onSelectWorld
    }

    private var visibleWorlds: [WorldProgress] {
        worldProgress.filter { $0.world != .survive }
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader("Explore the Universe", eyebrow: "\(visibleWorlds.count) Interconnected Worlds")

            LazyVGrid(columns: gridColumns, spacing: 16) {
                ForEach(visibleWorlds) { progress in
                    WorldProgressCard(progress: progress) {
                        onSelectWorld(progress.world)
                    }
                }
            }
        }
    }

    private var gridColumns: [GridItem] {
        if horizontalSizeClass == .regular {
            return [
                GridItem(.flexible(), spacing: 16),
                GridItem(.flexible(), spacing: 16),
                GridItem(.flexible(), spacing: 16)
            ]
        }
        return [GridItem(.flexible())]
    }
}

import SwiftUI

/// Restrained horizontal progress bar with semantic tint, Reduce Motion support,
/// and accessible percentage announcements.
public struct LinearProgressBar: View {
    private let progress: Double
    private let label: String
    private let tint: Color
    private let height: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        progress: Double,
        label: String = "Progress",
        tint: Color = SemanticColors.accent,
        height: CGFloat = 8
    ) {
        self.progress = min(max(0.0, progress), 1.0)
        self.label = label
        self.tint = tint
        self.height = height
    }

    public var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(SemanticColors.surfaceMuted)

                Capsule()
                    .fill(isCompleted ? SemanticColors.positive : tint)
                    .frame(width: max(0, proxy.size.width * progress))
                    .animation(
                        MotionManager.animation(AnimationPresets.interactiveSpring, reduceMotion: reduceMotion),
                        value: progress
                    )
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue("\(Int((progress * 100).rounded())) percent\(isCompleted ? ", completed" : "")")
    }

    private var isCompleted: Bool {
        progress >= 1.0
    }
}

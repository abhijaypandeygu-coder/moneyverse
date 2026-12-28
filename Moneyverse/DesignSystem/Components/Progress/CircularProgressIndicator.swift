import SwiftUI

/// Circular progress ring with optional center percentage readout and Reduce Motion support.
public struct CircularProgressIndicator: View {
    private let progress: Double
    private let label: String
    private let size: CGFloat
    private let lineWidth: CGFloat
    private let tint: Color
    private let showsPercentage: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        progress: Double,
        label: String = "Progress",
        size: CGFloat = 64,
        lineWidth: CGFloat = 6,
        tint: Color = SemanticColors.accent,
        showsPercentage: Bool = true
    ) {
        self.progress = min(max(0.0, progress), 1.0)
        self.label = label
        self.size = size
        self.lineWidth = lineWidth
        self.tint = tint
        self.showsPercentage = showsPercentage
    }

    public var body: some View {
        ZStack {
            Circle()
                .stroke(SemanticColors.surfaceMuted, lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    isCompleted ? SemanticColors.positive : tint,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(
                    MotionManager.animation(AnimationPresets.interactiveSpring, reduceMotion: reduceMotion),
                    value: progress
                )

            if showsPercentage {
                Text("\(Int((progress * 100).rounded()))%")
                    .moneyverseTypography(.percentage)
                    .foregroundStyle(SemanticColors.textPrimary)
            }
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue("\(Int((progress * 100).rounded())) percent\(isCompleted ? ", completed" : "")")
    }

    private var isCompleted: Bool {
        progress >= 1.0
    }
}

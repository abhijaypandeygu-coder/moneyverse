import SwiftUI

/// Multi-step milestone indicator showing completed, active, and upcoming nodes.
public struct MilestoneIndicator: View {
    private let totalMilestones: Int
    private let currentIndex: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(totalMilestones: Int, currentIndex: Int) {
        self.totalMilestones = max(1, totalMilestones)
        self.currentIndex = min(max(0, currentIndex), max(0, totalMilestones - 1))
    }

    public var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalMilestones, id: \.self) { index in
                let isCompleted = index < currentIndex
                let isCurrent = index == currentIndex

                HStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(nodeFill(isCompleted: isCompleted, isCurrent: isCurrent))
                            .frame(width: isCurrent ? 22 : 16, height: isCurrent ? 22 : 16)

                        if isCompleted {
                            Image(systemName: "checkmark")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(BrandColors.ivory)
                        }
                    }

                    if index < totalMilestones - 1 {
                        Rectangle()
                            .fill(isCompleted ? SemanticColors.positive : SemanticColors.border)
                            .frame(height: 2)
                    }
                }
                .animation(
                    MotionManager.animation(AnimationPresets.interactiveSpring, reduceMotion: reduceMotion),
                    value: currentIndex
                )
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Simulation milestones")
        .accessibilityValue("Step \(currentIndex + 1) of \(totalMilestones)")
    }

    private func nodeFill(isCompleted: Bool, isCurrent: Bool) -> Color {
        if isCompleted { return SemanticColors.positive }
        if isCurrent { return SemanticColors.accent }
        return SemanticColors.surfaceMuted
    }
}

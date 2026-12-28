import SwiftUI

/// Staggered editorial entrance animation inspired by Apple Wallet and modern fintech apps.
/// Respects Reduce Motion by revealing immediately without offset motion.
public struct StaggeredAppearModifier: ViewModifier {
    let delay: Double
    @State private var isVisible = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public func body(content: Content) -> some View {
        content
            .opacity(isVisible ? 1 : 0)
            .offset(y: isVisible || reduceMotion ? 0 : 14)
            .onAppear {
                if reduceMotion {
                    isVisible = true
                } else {
                    withAnimation(AnimationPresets.editorialEaseOut.delay(delay)) {
                        isVisible = true
                    }
                }
            }
    }
}

/// Compact horizontal pill stepper bar giving users a clean overview of multi-step world journeys.
public struct WorldStepStrip: View {
    private let titles: [String]
    private let currentIndex: Int
    private let onSelect: ((Int) -> Void)?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        titles: [String],
        currentIndex: Int,
        onSelect: ((Int) -> Void)? = nil
    ) {
        self.titles = titles
        self.currentIndex = currentIndex
        self.onSelect = onSelect
    }

    public var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(titles.enumerated()), id: \.offset) { index, title in
                    let isActive = index == currentIndex
                    let isDone = index < currentIndex

                    Button {
                        onSelect?(index)
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: isDone ? "checkmark.circle.fill" : (isActive ? "circle.inset.filled" : "circle"))
                                .font(.caption2.weight(.semibold))
                                .accessibilityHidden(true)

                            Text(title)
                                .font(FontStyles.navigationLabel)
                                .lineLimit(1)
                        }
                        .foregroundStyle(foreground(isActive: isActive, isDone: isDone))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(background(isActive: isActive, isDone: isDone))
                        .overlay(
                            Capsule()
                                .stroke(isActive ? SemanticColors.accent : SemanticColors.border, lineWidth: 1)
                        )
                        .clipShape(Capsule())
                    }
                    .buttonStyle(PressFeedbackButtonStyle())
                    .disabled(onSelect == nil)
                    .animation(
                        MotionManager.animation(AnimationPresets.interactiveSpring, reduceMotion: reduceMotion),
                        value: currentIndex
                    )
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func foreground(isActive: Bool, isDone: Bool) -> Color {
        if isActive { return SemanticColors.onGold }
        if isDone { return SemanticColors.positive }
        return SemanticColors.textSecondary
    }

    private func background(isActive: Bool, isDone: Bool) -> Color {
        if isActive { return SemanticColors.accent }
        if isDone { return SemanticColors.positive.opacity(0.12) }
        return SemanticColors.surface
    }
}

public extension View {
    /// Applies a subtle staggered fade + upward settle animation on appear.
    func moneyverseAppear(delay: Double = 0) -> some View {
        modifier(StaggeredAppearModifier(delay: delay))
    }
}

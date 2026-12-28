import SwiftUI

/// World 04 — RIPPLE introduction explaining original vs alternative timelines.
public struct RippleIntroductionView: View {
    private let recordedCount: Int
    private let onExploreTimeline: () -> Void
    private let onRunGuidedExample: () -> Void

    public init(
        recordedCount: Int,
        onExploreTimeline: @escaping () -> Void,
        onRunGuidedExample: @escaping () -> Void
    ) {
        self.recordedCount = recordedCount
        self.onExploreTimeline = onExploreTimeline
        self.onRunGuidedExample = onRunGuidedExample
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            CategoryLabel("WORLD 04 • RIPPLE", systemImage: "point.3.connected.trianglepath.dotted")

            Text("One decision. Multiple consequences. Different futures.")
                .moneyverseTypography(.worldHeadline)
                .foregroundStyle(SemanticColors.textPrimary)
                .accessibilityAddTraits(.isHeader)

            ElevatedCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("RIPPLE connects decisions across SURVIVE, DETECT, and GROW. Branch from any checkpoint to explore an alternative future without ever altering your original financial history.")
                        .moneyverseTypography(.bodyPrimary)
                        .foregroundStyle(SemanticColors.textPrimary)

                    Text(recordedCount > 0
                        ? "\(recordedCount) recorded decision(s) ready to inspect and branch."
                        : "No recorded decisions yet. You can run the guided ₹1,500 example right now or complete a world first.")
                        .moneyverseTypography(.bodySecondary)
                        .foregroundStyle(SemanticColors.textSecondary)
                }
            }

            if recordedCount > 0 {
                PrimaryButton("Open Decision Timeline", systemImage: "clock.arrow.circlepath", action: onExploreTimeline)
                SecondaryButton("Try Guided ₹1,500 Example", systemImage: "sparkles", action: onRunGuidedExample)
            } else {
                PrimaryButton("Try Guided ₹1,500 Example", systemImage: "sparkles", action: onRunGuidedExample)
                SecondaryButton("Inspect Empty Timeline", systemImage: "clock", action: onExploreTimeline)
            }
        }
    }
}

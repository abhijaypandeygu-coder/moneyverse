import SwiftUI

/// Accessible page indicator for horizontal multi-step flows such as Onboarding.
public struct PageIndicator: View {
    private enum Layout {
        static let activeWidth: CGFloat = 28
        static let inactiveWidth: CGFloat = 8
        static let dotHeight: CGFloat = 8
        static let spacing: CGFloat = 8
    }

    private let totalPages: Int
    private let currentPage: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(totalPages: Int, currentPage: Int) {
        self.totalPages = max(1, totalPages)
        self.currentPage = min(max(0, currentPage), max(0, totalPages - 1))
    }

    public var body: some View {
        HStack(spacing: Layout.spacing) {
            ForEach(0..<totalPages, id: \.self) { index in
                Capsule(style: .continuous)
                    .fill(index == currentPage ? AppColors.accentGold : AppColors.secondaryText.opacity(0.28))
                    .frame(
                        width: index == currentPage ? Layout.activeWidth : Layout.inactiveWidth,
                        height: Layout.dotHeight
                    )
                    .animation(
                        AppAnimations.respectingReduceMotion(AppAnimations.interactiveSpring, reduceMotion: reduceMotion),
                        value: currentPage
                    )
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Onboarding progress")
        .accessibilityValue("Page \(currentPage + 1) of \(totalPages)")
    }
}

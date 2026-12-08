import Foundation

/// Represents a single page in the three-step MONEYVERSE onboarding experience.
public struct OnboardingPage: Identifiable, Equatable, Sendable {
    public enum IllustrationKind: Equatable, Sendable {
        case branchingDecision
        case simulatedWallet
        case threeTimelines
    }

    public let id: Int
    public let eyebrow: String
    public let title: String
    public let description: String
    public let illustration: IllustrationKind
    public let requiresDisclaimerAcknowledgement: Bool

    public static let allPages: [OnboardingPage] = [
        OnboardingPage(
            id: 0,
            eyebrow: "YOUR MONEY, YOUR CHOICES",
            title: "Every decision creates a direction.",
            description: "Explore everyday financial situations and discover how your choices influence your future.",
            illustration: .branchingDecision,
            requiresDisclaimerAcknowledgement: false
        ),
        OnboardingPage(
            id: 1,
            eyebrow: "LEARN WITHOUT RISK",
            title: "Practice with nothing to lose.",
            description: "Experience realistic financial scenarios using fictional money. No real transactions or banking accounts are involved.",
            illustration: .simulatedWallet,
            requiresDisclaimerAcknowledgement: false
        ),
        OnboardingPage(
            id: 2,
            eyebrow: "SEE THE RIPPLE",
            title: "One choice. Many possible futures.",
            description: "Compare alternative outcomes and understand the long-term impact of your decisions.",
            illustration: .threeTimelines,
            requiresDisclaimerAcknowledgement: true
        )
    ]
}

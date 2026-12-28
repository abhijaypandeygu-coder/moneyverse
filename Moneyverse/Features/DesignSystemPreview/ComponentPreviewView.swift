import SwiftUI

/// Showcases every reusable button, card, badge, progress, and navigation component.
public struct ComponentPreviewView: View {
    @State private var selectedDecision = 0
    @State private var progressValue: Double = 0.65
    @State private var isAcknowledged = false

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            buttonsSection
            badgesSection
            progressSection
            cardsSection
            navigationSection
        }
    }

    private var buttonsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Buttons", eyebrow: "44x44 pt Minimum Targets")

            StandardCard {
                VStack(spacing: 12) {
                    PrimaryButton("Primary Action", systemImage: "arrow.right") {}
                    PrimaryButton("Loading State", isLoading: true) {}
                    PrimaryButton("Disabled Primary", isEnabled: false) {}

                    HStack(spacing: 12) {
                        SecondaryButton("Secondary", systemImage: "slider.horizontal.3") {}
                        TertiaryButton("Tertiary", systemImage: "chevron.right") {}
                        IconButton(systemImage: "bell.fill", accessibilityLabel: "Notifications") {}
                    }

                    DestructiveButton("Destructive Action") {}
                }
            }
        }
    }

    private var badgesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Badges & Indicators", eyebrow: "Semantic Status")

            StandardCard {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) {
                        SuccessBadge("Stable")
                        RiskBadge("High Risk")
                        InformationBadge("Simulation")
                        StatusBadge("Pending", tone: .warning)
                    }

                    HStack(spacing: 10) {
                        FinancialIndicator("+$420.00", direction: .positive)
                        FinancialIndicator("-$185.00", direction: .negative)
                        FinancialIndicator("$0.00", direction: .neutral)
                    }

                    CategoryLabel("RIPPLE EFFECT", systemImage: "point.3.connected.trianglepath.dotted")
                }
            }
        }
    }

    private var progressSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Progress Indicators", eyebrow: "Animated & Accessible")

            StandardCard {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 20) {
                        CircularProgressIndicator(progress: progressValue, label: "World Completion")
                        VStack(alignment: .leading, spacing: 10) {
                            WorldProgressIndicator(worldTitle: "SURVIVE", completedSteps: 3, totalSteps: 5)
                            FinancialProgressIndicator(
                                title: "Emergency Fund",
                                currentAmount: "$1,950",
                                targetAmount: "$3,000",
                                progress: progressValue
                            )
                        }
                    }

                    MilestoneIndicator(totalMilestones: 4, currentIndex: 2)
                    PageIndicator(totalPages: 3, currentPage: 1)

                    HStack(spacing: 12) {
                        SecondaryButton("Decrease") {
                            progressValue = max(0.0, progressValue - 0.15)
                        }
                        SecondaryButton("Increase") {
                            progressValue = min(1.0, progressValue + 0.15)
                        }
                    }
                }
            }
        }
    }

    private var cardsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Cards", eyebrow: "Editorial Surfaces")

            FinancialCard(
                title: "Simulated Net Worth",
                formattedAmount: "$14,820.00",
                subtitle: "Projected 12-month outcome across selected choices",
                deltaText: "+$1,240.00",
                deltaDirection: .positive
            )

            InformationCard(
                title: "Compound Interest",
                message: "Consistent monthly contributions compound over time, accelerating long-term growth.",
                badgeText: "GROW"
            )

            InsightCard(
                category: "Ripple Insight",
                title: "Small recurring fees erode emergency buffers",
                explanation: "Avoiding high-interest short-term credit preserves $640 in annual liquidity.",
                sentiment: .positive
            )

            DecisionCard(
                title: "Allocate 20% to Emergency Reserve",
                description: "Builds a 3-month cushion before investing in higher-volatility assets.",
                impactText: "+$400 / mo",
                impactDirection: .positive,
                isSelected: selectedDecision == 0
            ) {
                selectedDecision = 0
            }

            DecisionCard(
                title: "Finance Purchase with 18% APR Credit",
                description: "Preserves immediate cash but increases monthly debt obligations.",
                impactText: "-$95 / mo",
                impactDirection: .negative,
                isSelected: selectedDecision == 1
            ) {
                selectedDecision = 1
            }

            DisclaimerCard(isAcknowledged: $isAcknowledged)
        }
    }

    private var navigationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Navigation Components", eyebrow: "Consistent Chrome")

            StandardCard(padding: 0) {
                CustomNavigationBar(title: "SURVIVE", subtitle: "World 01", onBack: {}) {
                    NavigationActionButton("Overview", systemImage: "chart.bar") {}
                }
            }

            WorldNavigationCard(route: .worldRipple, statusText: "Preview", progress: 0.5) {}
        }
    }
}

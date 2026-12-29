import SwiftUI

/// Main MONEYVERSE Financial Command Centre dashboard.
///
/// Organized into clear editorial bands with staggered entrance animations,
/// numeric transitions, Light/Dark quick toggle, and subtle sound/haptic feedback.
public struct DashboardView: View {
    @State private var viewModel: DashboardViewModel
    @State private var showMoreSection = false
    private let soundManager: SoundManager
    private let languageManager: LanguageManager
    @Environment(\.colorScheme) private var colorScheme

    public init(coordinator: AppCoordinator) {
        let vm = DashboardViewModel(
            store: coordinator.financialStore,
            coordinator: coordinator
        )
        self._viewModel = State(initialValue: vm)
        self.soundManager = coordinator.dependencies.soundManager
        self.languageManager = coordinator.dependencies.languageManager
    }

    public var body: some View {
        let copy = languageManager.copy
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                if let errorMessage = viewModel.persistenceErrorMessage {
                    errorBanner(message: errorMessage)
                }

                DashboardHeaderView(
                    profile: viewModel.profile,
                    onOpenProfile: {
                        soundManager.play(.tap)
                        viewModel.openPersonalBudget()
                    },
                    onOpenSettings: {
                        soundManager.play(.tap)
                        viewModel.openSettings()
                    }
                )
                .moneyverseAppear(delay: 0.00)

                // Band 1: Compact Financial Snapshot
                VStack(alignment: .leading, spacing: 12) {
                    CashBalanceCard(summary: viewModel.summary)
                        .moneyverseShimmer(duration: 4.6, opacity: 0.14)
                    SavingsDebtOverview(summary: viewModel.summary)
                }
                .moneyverseAppear(delay: 0.04)

                // Band 2: Quick Actions (2x2 Grid right above the fold)
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(copy.quickAccess, eyebrow: copy.toolkitEyebrow)

                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 12),
                            GridItem(.flexible(), spacing: 12)
                        ],
                        spacing: 12
                    ) {
                        quickTile(
                            title: copy.myBudgetTitle,
                            subtitle: copy.budgetSubtitle,
                            icon: "wallet.pass.fill",
                            tint: BrandColors.gold
                        ) {
                            soundManager.play(.confirm)
                            viewModel.openPersonalBudget()
                        }

                        quickTile(
                            title: copy.learnTitle,
                            subtitle: copy.reelsSubtitle,
                            icon: "play.rectangle.fill",
                            tint: BrandColors.positiveGreen
                        ) {
                            soundManager.play(.confirm)
                            viewModel.openLearn()
                        }

                        quickTile(
                            title: copy.storiesTitle,
                            subtitle: copy.storiesSubtitle,
                            icon: "text.book.closed.fill",
                            tint: BrandColors.riskCoral
                        ) {
                            soundManager.play(.confirm)
                            viewModel.openStories()
                        }

                        quickTile(
                            title: copy.finalReportTitle,
                            subtitle: copy.reportSubtitle,
                            icon: "doc.richtext.fill",
                            tint: Color(hex: "6B9BD1")
                        ) {
                            soundManager.play(.confirm)
                            viewModel.openFinalReport()
                        }
                    }
                }
                .moneyverseAppear(delay: 0.08)

                // Band 3: 3 Interconnected Worlds (DETECT · GROW · RIPPLE)
                WorldNavigationSection(
                    worldProgress: viewModel.profile.worldProgress,
                    onSelectWorld: { world in
                        soundManager.play(.confirm)
                        viewModel.openWorld(world)
                    }
                )
                .moneyverseAppear(delay: 0.12)

                // Band 4: Compact Stability + Performance Row
                VStack(spacing: 12) {
                    StabilityOverviewCard(stability: viewModel.stability) {
                        soundManager.play(.tap)
                        viewModel.isShowingStabilityExplanation = true
                    }

                    quickTile(
                        title: copy.performanceTitle,
                        subtitle: copy.performanceSubtitle,
                        icon: "chart.bar.doc.horizontal.fill",
                        tint: BrandColors.gold
                    ) {
                        soundManager.play(.confirm)
                        viewModel.openPerformance()
                    }
                }
                .moneyverseAppear(delay: 0.16)

                // Band 5: Collapsible Secondary Details (keeps Home short!)
                DisclosureGroup(isExpanded: $showMoreSection) {
                    VStack(alignment: .leading, spacing: 14) {
                        NetWorthCard(summary: viewModel.summary)
                            .moneyverseOrbitBorder(duration: 14.0, opacity: 0.24)
                        JourneyProgressView(progress: viewModel.journeyProgress)
                        DecisionOfTheDayCard(
                            decision: viewModel.dailyDecision,
                            onExplore: {
                                soundManager.play(.ripple)
                                viewModel.openDailyDecisionWorld()
                            }
                        )
                        GoalsOverviewView(
                            goals: viewModel.topGoals,
                            completedMilestonesCount: viewModel.completedMilestonesCount,
                            totalMilestonesCount: viewModel.profile.milestones.count,
                            onSelectGoal: { goal in
                                soundManager.play(.tap)
                                viewModel.openGoalDetail(goal)
                            },
                            onViewAll: {
                                soundManager.play(.tap)
                                viewModel.openGoals()
                            }
                        )
                        InsightsEntryView(
                            insights: viewModel.recentInsights,
                            onOpenInsights: {
                                soundManager.play(.tap)
                                viewModel.openInsights()
                            }
                        )
                    }
                    .padding(.top, 12)
                } label: {
                    Text(copy.moreSectionTitle)
                        .moneyverseTypography(.cardTitle)
                        .foregroundStyle(SemanticColors.textPrimary)
                }
                .tint(SemanticColors.accent)
                .padding(16)
                .background(SemanticColors.surface)
                .clipShape(RoundedRectangle(cornerRadius: AccessibilityConstants.cardCornerRadius, style: .continuous))
            }
            .padding(18)
            .frame(maxWidth: 960)
            .frame(maxWidth: .infinity)
        }
        .moneyverseBackground(.dashboard)
        .navigationTitle("MONEYVERSE")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            ToolbarItem(placement: .automatic) {
                NavigationActionButton(
                    colorScheme == .dark ? "Light" : "Dark",
                    systemImage: colorScheme == .dark ? "sun.max.fill" : "moon.fill"
                ) {
                    soundManager.play(.tap)
                    viewModel.toggleAppearance(currentColorScheme: colorScheme)
                }
            }
        }
        .sheet(isPresented: $viewModel.isShowingStabilityExplanation) {
            StabilityExplanationSheet(stability: viewModel.stability)
        }
    }

    private func quickTile(
        title: String,
        subtitle: String,
        icon: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            ElevatedCard(padding: 16) {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(tint.opacity(0.16))
                            .frame(width: 44, height: 44)
                        Image(systemName: icon)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(tint)
                            .moneyverseBreathing(minScale: 0.94, maxScale: 1.07, duration: 2.8)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .moneyverseTypography(.cardTitle)
                            .foregroundStyle(SemanticColors.textPrimary)
                            .lineLimit(1)
                        Text(subtitle)
                            .font(FontStyles.caption)
                            .foregroundStyle(SemanticColors.textSecondary)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(SemanticColors.textTertiary)
                }
            }
        }
        .buttonStyle(PressFeedbackButtonStyle())
    }

    private func errorBanner(message: String) -> some View {
        StandardCard(borderColor: SemanticColors.negative.opacity(0.6)) {
            HStack(alignment: .top, spacing: 12) {
                RiskBadge("Storage Notice")
                Text(message)
                    .moneyverseTypography(.bodySecondary)
                    .foregroundStyle(SemanticColors.textPrimary)
                Spacer()
                TertiaryButton("Dismiss") {
                    soundManager.play(.tap)
                    viewModel.dismissError()
                }
            }
        }
    }
}

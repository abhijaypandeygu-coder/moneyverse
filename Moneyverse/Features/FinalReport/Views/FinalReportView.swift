import Charts
import SwiftUI

/// Module 12 — Final Financial Report & Reflection System.
///
/// Unifies final balance reconciliation, chronological decisions, report charts,
/// strengths & weaknesses, isolated Module 8 alternative outcomes, and persistent
/// takeaways/reflections into one editorial experience.
public struct FinalReportView: View {
    @State private var viewModel: FinalReportViewModel
    private let soundManager: SoundManager

    public init(coordinator: AppCoordinator) {
        self._viewModel = State(initialValue: FinalReportViewModel(coordinator: coordinator))
        self.soundManager = coordinator.dependencies.soundManager
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                headerCard
                    .moneyverseAppear(delay: 0.00)

                WorldStepStrip(
                    titles: ReportSectionTab.allCases.map(\.title),
                    currentIndex: viewModel.selectedTab.rawValue
                ) { index in
                    if let tab = ReportSectionTab(rawValue: index) {
                        soundManager.play(.tap)
                        withAnimation(AnimationPresets.interactiveSpring) {
                            viewModel.selectedTab = tab
                        }
                    }
                }
                .moneyverseAppear(delay: 0.04)

                if let message = viewModel.statusMessage {
                    StatusBadge(message, tone: .positive)
                }

                if let report = viewModel.report {
                    tabContent(for: report)
                        .moneyverseAppear(delay: 0.08)

                    disclaimerFooter(report.disclaimer)
                }
            }
            .padding(20)
            .frame(maxWidth: 960)
            .frame(maxWidth: .infinity)
        }
        .moneyverseBackground(.dashboard)
        .navigationTitle("FINAL REPORT")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            ToolbarItem(placement: .automatic) {
                NavigationActionButton("Save Snapshot", systemImage: "square.and.arrow.down") {
                    soundManager.play(.confirm)
                    viewModel.refreshReport(saveSnapshot: true)
                }
            }
        }
        .sheet(item: $viewModel.selectedDecisionDetail) { entry in
            decisionDetailSheet(entry)
        }
        .onAppear {
            viewModel.refreshReport(saveSnapshot: false)
        }
    }

    // MARK: - Header

    private var headerCard: some View {
        ElevatedCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    CategoryLabel("Module 12 · Final Report", systemImage: "doc.richtext.fill")
                    Spacer()
                    if let report = viewModel.report {
                        StatusBadge(
                            report.isJourneyComplete ? "Journey Complete" : "In Progress",
                            tone: report.isJourneyComplete ? .positive : .informational
                        )
                    }
                }

                Text("See where you ended. Understand how you got there.")
                    .moneyverseTypography(.cardTitle)
                    .foregroundStyle(SemanticColors.textPrimary)

                if let report = viewModel.report {
                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("FINAL NET WORTH")
                                .font(FontStyles.caption)
                                .foregroundStyle(SemanticColors.textSecondary)
                            Text(report.balanceSummary.finalNetWorth.formatted())
                                .moneyverseTypography(.financialLarge)
                                .foregroundStyle(SemanticColors.textPrimary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("DECISIONS")
                                .font(FontStyles.caption)
                                .foregroundStyle(SemanticColors.textSecondary)
                            Text("\(report.decisionSummary.totalDecisions)")
                                .moneyverseTypography(.financialLarge)
                                .foregroundStyle(SemanticColors.accent)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func tabContent(for report: FinalFinancialReport) -> some View {
        switch viewModel.selectedTab {
        case .balance:
            balanceSection(report.balanceSummary)
        case .decisions:
            decisionsSection(report.decisionSummary)
        case .report:
            reportOutcomeSection(report)
        case .insights:
            insightsSection(report)
        case .alternative:
            alternativeSection(report)
        case .takeaways:
            takeawaysSection(report)
        }
    }

    // MARK: - 12.1 Balance Section

    private func balanceSection(_ summary: FinalBalanceSummary) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(
                "Final Balance Reconciliation",
                subtitle: "Authoritative Module 4 balances in integer paise. Internal transfers are never double-counted."
            )

            StandardCard {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Net Worth Change")
                        .moneyverseTypography(.cardTitle)
                        .foregroundStyle(SemanticColors.textPrimary)

                    HStack {
                        FinancialIndicator(
                            summary.netWorthChange.formatted(showSign: true),
                            direction: summary.netWorthChange.isNegative ? .negative : (summary.netWorthChange.isPositive ? .positive : .neutral)
                        )
                        Spacer()
                        Text(FinalBalanceSummary.formattedPercentage(summary.netWorthChangePercent))
                            .moneyverseTypography(.financialMetadata)
                            .foregroundStyle(SemanticColors.textSecondary)
                    }

                    Divider().overlay(SemanticColors.divider)

                    AccessibleFinancialRow(label: "Initial Net Worth", value: summary.initialNetWorth.formatted())
                    AccessibleFinancialRow(label: "Final Assets (Cash + Savings)", value: summary.finalAssets.formatted())
                    AccessibleFinancialRow(label: "Final Liabilities (Debt)", value: summary.finalLiabilities.formatted())
                }
            }

            StandardCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Available Cash")
                        .moneyverseTypography(.cardTitle)
                    AccessibleFinancialRow(label: "Initial Cash", value: summary.initialCash.formatted())
                    AccessibleFinancialRow(label: "External Inflows", value: summary.cashInflows.formatted(showSign: true))
                    AccessibleFinancialRow(label: "External Outflows", value: summary.cashOutflows.formatted())
                    AccessibleFinancialRow(label: "Final Cash", value: summary.finalCash.formatted())
                }
            }

            StandardCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Savings & Internal Transfers")
                        .moneyverseTypography(.cardTitle)
                    AccessibleFinancialRow(label: "Initial Savings", value: summary.initialSavings.formatted())
                    AccessibleFinancialRow(label: "Contributions", value: summary.savingsContributions.formatted())
                    AccessibleFinancialRow(label: "Withdrawals", value: summary.savingsWithdrawals.formatted())
                    AccessibleFinancialRow(label: "Internal Cash → Savings", value: summary.internalTransfersToSavings.formatted())
                    AccessibleFinancialRow(label: "Internal Savings → Cash", value: summary.internalTransfersToCash.formatted())
                    AccessibleFinancialRow(label: "Final Savings", value: summary.finalSavings.formatted())
                }
            }

            StandardCard {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Debt (Liability)")
                            .moneyverseTypography(.cardTitle)
                        Spacer()
                        if summary.finalDebt.isPositive {
                            RiskBadge("Liability")
                        } else {
                            SuccessBadge("Debt-Free")
                        }
                    }
                    AccessibleFinancialRow(label: "Initial Debt", value: summary.initialDebt.formatted())
                    AccessibleFinancialRow(label: "Borrowed", value: summary.debtBorrowed.formatted())
                    AccessibleFinancialRow(label: "Repaid", value: summary.debtRepaid.formatted())
                    AccessibleFinancialRow(label: "Interest Applied", value: summary.debtInterestApplied.formatted())
                    AccessibleFinancialRow(label: "Final Debt", value: summary.finalDebt.formatted())
                }
            }
        }
    }

    // MARK: - 12.2 Decisions Section

    private func decisionsSection(_ summary: DecisionSummaryReport) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(
                "Decision Summary",
                subtitle: "Immutable chronological record across your simulation worlds."
            )

            if summary.entries.isEmpty {
                InformationCard(
                    title: "No Decisions Recorded Yet",
                    message: "Explore SURVIVE, DETECT, or GROW to record decisions. This report never invents historical activity."
                )
            } else {
                StandardCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("By World")
                            .moneyverseTypography(.cardTitle)
                        ForEach(summary.countsByWorld) { item in
                            HStack {
                                Text(item.world.title)
                                    .moneyverseTypography(.bodyPrimary)
                                    .foregroundStyle(SemanticColors.textPrimary)
                                Spacer()
                                StatusBadge("\(item.count) decision\(item.count == 1 ? "" : "s")", tone: .informational)
                            }
                        }
                    }
                }

                if !summary.turningPoints.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Key Turning Points")
                            .moneyverseTypography(.sectionHeading)
                        ForEach(summary.turningPoints) { entry in
                            decisionRow(entry, highlight: true)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Chronological Timeline")
                        .moneyverseTypography(.sectionHeading)
                    ForEach(summary.entries) { entry in
                        decisionRow(entry, highlight: false)
                    }
                }
            }
        }
    }

    private func decisionRow(_ entry: ReportDecisionEntry, highlight: Bool) -> some View {
        Button {
            soundManager.play(.tap)
            viewModel.selectedDecisionDetail = entry
        } label: {
            StandardCard(borderColor: highlight ? SemanticColors.accent : SemanticColors.border) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("#\(entry.sequenceNumber) · \(entry.world.title)")
                            .font(FontStyles.caption)
                            .foregroundStyle(SemanticColors.textSecondary)
                        Spacer()
                        if entry.isTurningPoint {
                            StatusBadge("Turning Point", tone: .warning)
                        }
                    }
                    Text(entry.decisionTitle)
                        .moneyverseTypography(.cardTitle)
                        .foregroundStyle(SemanticColors.textPrimary)
                        .multilineTextAlignment(.leading)
                    Text(entry.selectedOptionTitle)
                        .moneyverseTypography(.bodySecondary)
                        .foregroundStyle(SemanticColors.textSecondary)
                        .multilineTextAlignment(.leading)
                    HStack {
                        FinancialIndicator(
                            entry.netWorthDelta.formatted(showSign: true),
                            direction: entry.netWorthDelta.isNegative ? .negative : (entry.netWorthDelta.isPositive ? .positive : .neutral)
                        )
                        Spacer()
                        Text("Stability: \(entry.stabilityDelta >= 0 ? "+\(entry.stabilityDelta)" : "\(entry.stabilityDelta)") pts")
                            .font(FontStyles.caption)
                            .foregroundStyle(SemanticColors.textSecondary)
                    }
                }
            }
        }
        .buttonStyle(PressFeedbackButtonStyle())
    }

    // MARK: - 12.3 Report & Charts Section

    private func reportOutcomeSection(_ report: FinalFinancialReport) -> some View {
        let outcome = report.reportOutcome
        return VStack(alignment: .leading, spacing: 14) {
            SectionHeader(
                "Financial Report",
                subtitle: "Composition and net-worth progression distinguishing assets from liabilities."
            )

            ElevatedCard {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(outcome.outcomeLabel)
                            .moneyverseTypography(.cardTitle)
                            .foregroundStyle(SemanticColors.textPrimary)
                        Spacer()
                        StatusBadge("\(outcome.stabilityScore)/100 · \(outcome.stabilityClassification)", tone: outcome.stabilityScore >= 60 ? .positive : .risk)
                    }
                    Text(outcome.outcomeExplanation)
                        .moneyverseTypography(.bodySecondary)
                        .foregroundStyle(SemanticColors.textSecondary)
                }
            }

            StandardCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Final Balance Composition")
                        .moneyverseTypography(.cardTitle)
                    Chart(outcome.compositionItems) { item in
                        BarMark(
                            x: .value("Category", item.label),
                            y: .value("Rupees", max(0, Double(item.amount.minorUnits) / 100.0))
                        )
                        .foregroundStyle(item.isLiability ? SemanticColors.negative : (item.id == "savings" ? SemanticColors.positive : SemanticColors.accent))
                        .cornerRadius(6)
                    }
                    .frame(height: 180)
                    .accessibilityLabel("Bar chart comparing cash, savings, and debt liability.")

                    Text("Debt is shown separately as a liability rather than an asset.")
                        .font(FontStyles.caption)
                        .foregroundStyle(SemanticColors.textSecondary)
                }
            }

            StandardCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Initial vs Final Net Worth")
                        .moneyverseTypography(.cardTitle)
                    Chart {
                        BarMark(
                            x: .value("Stage", "Initial"),
                            y: .value("Net Worth", Double(report.balanceSummary.initialNetWorth.minorUnits) / 100.0)
                        )
                        .foregroundStyle(SemanticColors.textTertiary)
                        .cornerRadius(6)

                        BarMark(
                            x: .value("Stage", "Final"),
                            y: .value("Net Worth", Double(report.balanceSummary.finalNetWorth.minorUnits) / 100.0)
                        )
                        .foregroundStyle(SemanticColors.accent)
                        .cornerRadius(6)
                    }
                    .frame(height: 160)
                    .accessibilityLabel("Comparison chart of initial and final net worth.")
                }
            }

            StandardCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("External Cash Flow")
                        .moneyverseTypography(.cardTitle)
                    AccessibleFinancialRow(label: "External Inflows", value: outcome.externalInflows.formatted())
                    AccessibleFinancialRow(label: "External Outflows", value: outcome.externalOutflows.formatted())
                    AccessibleFinancialRow(label: "Net External Flow", value: outcome.netExternalCashFlow.formatted(showSign: true))
                    AccessibleFinancialRow(label: "Internal Transfers (Excluded from wealth change)", value: outcome.internalTransfers.formatted())
                }
            }

            SecondaryButton("Open Full Performance Evaluation", systemImage: "chart.bar.doc.horizontal.fill") {
                soundManager.play(.tap)
                viewModel.openPerformance()
            }
        }
    }

    // MARK: - 12.4 Strengths & Weaknesses Section

    private func insightsSection(_ report: FinalFinancialReport) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(
                "Strengths & Areas to Improve",
                subtitle: "Evidence-backed insights distinguishing decision quality from outcome quality."
            )

            if !report.hasSufficientInsightData {
                InformationCard(
                    title: "Not enough recorded decisions",
                    message: "Not enough recorded decisions to identify a reliable pattern. Complete at least \(FinalReportBuilderService.minimumDecisionsForPatternInsights) decisions across the simulation worlds."
                )
            } else {
                ForEach(report.insights) { insight in
                    StandardCard(borderColor: insight.kind == .strength ? SemanticColors.positive.opacity(0.45) : SemanticColors.negative.opacity(0.45)) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                if insight.kind == .strength {
                                    SuccessBadge(insight.kind.rawValue)
                                } else {
                                    RiskBadge(insight.kind.rawValue)
                                }
                                Spacer()
                            }
                            Text(insight.title)
                                .moneyverseTypography(.cardTitle)
                                .foregroundStyle(SemanticColors.textPrimary)
                            Text(insight.evidenceDetail)
                                .moneyverseTypography(.bodyPrimary)
                                .foregroundStyle(SemanticColors.textSecondary)
                            Divider().overlay(SemanticColors.divider)
                            Text("Decision quality: \(insight.decisionQualityNote)")
                                .font(FontStyles.caption)
                                .foregroundStyle(SemanticColors.textSecondary)
                            Text("Outcome quality: \(insight.outcomeQualityNote)")
                                .font(FontStyles.caption)
                                .foregroundStyle(SemanticColors.textSecondary)

                            if insight.relatedLessonID != nil {
                                TertiaryButton("Review Concept in LEARN") {
                                    soundManager.play(.tap)
                                    viewModel.openLearn()
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - 12.5 Alternative Outcome Section

    private func alternativeSection(_ report: FinalFinancialReport) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(
                "Alternative Outcome Comparison",
                subtitle: "Powered by Module 8 RIPPLE isolated branches. Actual history is never modified."
            )

            if report.alternativeOutcomes.isEmpty {
                InformationCard(
                    title: "No Alternative Branches Yet",
                    message: "Create an isolated what-if branch in RIPPLE to compare an alternative decision against your actual financial path."
                )
                PrimaryButton("Explore RIPPLE", systemImage: "point.3.connected.trianglepath.dotted") {
                    soundManager.play(.ripple)
                    viewModel.openRipple()
                }
            } else {
                if report.alternativeOutcomes.count > 1 {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(report.alternativeOutcomes) { alt in
                                let isSelected = viewModel.selectedAlternative?.id == alt.id
                                Button {
                                    soundManager.play(.tap)
                                    viewModel.selectedAlternativeID = alt.id
                                } label: {
                                    StatusBadge(alt.branchName, tone: isSelected ? .positive : .informational)
                                }
                                .buttonStyle(PressFeedbackButtonStyle())
                            }
                        }
                    }
                }

                if let selected = viewModel.selectedAlternative {
                    StandardCard {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                StatusBadge("ACTUAL PATH", tone: .positive)
                                Text("vs")
                                    .font(FontStyles.caption)
                                    .foregroundStyle(SemanticColors.textSecondary)
                                StatusBadge("HYPOTHETICAL", tone: .warning)
                            }
                            Text(selected.branchName)
                                .moneyverseTypography(.cardTitle)
                            Text("Branching from: \(selected.causeDecisionTitle)")
                                .font(FontStyles.caption)
                                .foregroundStyle(SemanticColors.textSecondary)

                            Divider().overlay(SemanticColors.divider)

                            AccessibleFinancialRow(
                                label: "Actual Net Worth",
                                value: selected.comparison.primaryOutcome.netWorth.formatted()
                            )
                            AccessibleFinancialRow(
                                label: "Hypothetical Net Worth",
                                value: selected.comparison.alternativeOutcome.netWorth.formatted()
                            )
                            AccessibleFinancialRow(
                                label: "Net Worth Difference",
                                value: selected.comparison.netWorthDifference.formatted(showSign: true)
                            )
                            AccessibleFinancialRow(
                                label: "Stability Difference",
                                value: "\(selected.comparison.stabilityDifference >= 0 ? "+\(selected.comparison.stabilityDifference)" : "\(selected.comparison.stabilityDifference)") pts"
                            )

                            Text(selected.explanation)
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textSecondary)
                        }
                    }

                    SecondaryButton("Manage Branches in RIPPLE", systemImage: "point.3.connected.trianglepath.dotted") {
                        soundManager.play(.ripple)
                        viewModel.openRipple()
                    }
                }
            }
        }
    }

    // MARK: - 12.6 Final Takeaways & Reflection

    private func takeawaysSection(_ report: FinalFinancialReport) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(
                "Final Takeaways & Reflection",
                subtitle: "Turn your simulation results into lasting financial habits."
            )

            ForEach(report.takeaways) { item in
                InsightCard(
                    title: item.title,
                    message: "\(item.summary)\n\nAction tip: \(item.actionTip)"
                )
            }

            SectionHeader(
                "Personal Reflection (Optional)",
                subtitle: "Notes are stored locally on your device and cleared on simulation reset."
            )

            ForEach(report.reflectionPrompts) { prompt in
                StandardCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(prompt.question)
                            .moneyverseTypography(.cardTitle)
                            .foregroundStyle(SemanticColors.textPrimary)
                        Text(prompt.guidance)
                            .font(FontStyles.caption)
                            .foregroundStyle(SemanticColors.textSecondary)

                        TextEditor(text: Binding(
                            get: { viewModel.reflectionDrafts[prompt.id] ?? "" },
                            set: { viewModel.reflectionDrafts[prompt.id] = $0 }
                        ))
                        .frame(minHeight: 74)
                        .padding(8)
                        .background(SemanticColors.surfaceMuted)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .accessibilityLabel(prompt.question)

                        HStack {
                            if let savedAt = viewModel.savedReflectionTimestamps[prompt.id] {
                                Text("Saved \(savedAt.formatted(date: .omitted, time: .shortened))")
                                    .font(FontStyles.caption)
                                    .foregroundStyle(SemanticColors.positive)
                            }
                            Spacer()
                            SecondaryButton("Save Note", systemImage: "checkmark") {
                                soundManager.play(.confirm)
                                viewModel.saveReflection(for: prompt.id)
                            }
                            .frame(maxWidth: 160)
                        }
                    }
                }
            }

            PrimaryButton("Continue Learning in LEARN", systemImage: "book.pages.fill") {
                soundManager.play(.confirm)
                viewModel.openLearn()
            }
        }
    }

    // MARK: - Helpers

    private func disclaimerFooter(_ text: String) -> some View {
        Text(text)
            .font(FontStyles.caption)
            .foregroundStyle(SemanticColors.textTertiary)
            .padding(.top, 8)
    }

    private func decisionDetailSheet(_ entry: ReportDecisionEntry) -> some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    CategoryLabel("#\(entry.sequenceNumber) · \(entry.world.title)", systemImage: "clock")
                    Text(entry.decisionTitle)
                        .moneyverseTypography(.screenHeading)
                    Text("Selected choice: \(entry.selectedOptionTitle)")
                        .moneyverseTypography(.bodyPrimary)
                        .foregroundStyle(SemanticColors.textSecondary)

                    StandardCard {
                        VStack(alignment: .leading, spacing: 8) {
                            AccessibleFinancialRow(label: "Before Net Worth", value: entry.beforeNetWorth.formatted())
                            AccessibleFinancialRow(label: "After Net Worth", value: entry.afterNetWorth.formatted())
                            AccessibleFinancialRow(label: "Net Worth Delta", value: entry.netWorthDelta.formatted(showSign: true))
                            AccessibleFinancialRow(label: "Stability", value: "\(entry.beforeStability) → \(entry.afterStability)")
                        }
                    }

                    InsightCard(title: "Outcome", message: entry.outcomeNarrative)
                    InformationCard(title: "Lesson", message: entry.educationalLesson)
                }
                .padding(20)
            }
            .moneyverseBackground(.dashboard)
            .navigationTitle("Decision Detail")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button("Done") { viewModel.selectedDecisionDetail = nil }
                }
            }
        }
    }
}

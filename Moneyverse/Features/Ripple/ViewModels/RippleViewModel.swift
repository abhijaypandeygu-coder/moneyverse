import Foundation
import Observation

public enum RippleStep: Int, Equatable, CaseIterable, Sendable {
    case introduction = 0
    case timeline = 1
    case visualization = 2
    case comparison = 3
    case replay = 4
    case reflection = 5
    case completion = 6

    public var title: String {
        switch self {
        case .introduction: return "Intro"
        case .timeline: return "Timeline"
        case .visualization: return "Ripple"
        case .comparison: return "Compare"
        case .replay: return "Replay"
        case .reflection: return "Reflect"
        case .completion: return "Summary"
        }
    }
}

/// Master ViewModel for World 04 — RIPPLE.
///
/// Maintains strict separation between immutable Original History, isolated Alternative
/// Branches, and the authoritative `FinancialSimulationStore`.
@MainActor
@Observable
public final class RippleViewModel {
    public var currentStep: RippleStep
    public private(set) var originalTimeline: RippleTimeline
    public private(set) var branches: [TimelineBranch]
    public private(set) var selectedBranch: TimelineBranch?
    public private(set) var activeComparison: FutureComparison?
    public private(set) var activeReflection: ReflectionSummary?
    public var replaySession: ReplaySession
    public var selectedEventID: String?
    public var rippleTriggerCount = 0
    public var errorMessage: String?

    private let financialStateService: FinancialStateService
    private let timelineService: TimelineService
    private let consequenceEngine: ConsequenceEngine
    private let branchService: TimelineBranchService
    private let comparisonService: FutureComparisonService
    private let replayService: ReplayService
    private let reflectionService: ReflectionService
    private let onReturnToDashboard: () -> Void

    public init(
        financialStateService: FinancialStateService,
        branchService: TimelineBranchService? = nil,
        timelineService: TimelineService = TimelineService(),
        consequenceEngine: ConsequenceEngine = ConsequenceEngine(),
        comparisonService: FutureComparisonService = FutureComparisonService(),
        replayService: ReplayService = ReplayService(),
        reflectionService: ReflectionService = ReflectionService(),
        onReturnToDashboard: @escaping () -> Void
    ) {
        let resolvedBranchService = branchService ?? TimelineBranchService(configuration: financialStateService.store.configuration)
        self.financialStateService = financialStateService
        self.branchService = resolvedBranchService
        self.timelineService = timelineService
        self.consequenceEngine = consequenceEngine
        self.comparisonService = comparisonService
        self.replayService = replayService
        self.reflectionService = reflectionService
        self.onReturnToDashboard = onReturnToDashboard

        let historyEntries = financialStateService.retrieveDecisionHistory()
        let initialState = financialStateService.currentFinancialState()
        let initialStability = financialStateService.calculateStability().score
        let timeline = timelineService.buildOriginalTimeline(
            from: historyEntries,
            initialState: initialState,
            initialStabilityScore: initialStability
        )
        self.originalTimeline = timeline

        let savedBranches = resolvedBranchService.loadBranches()
        self.branches = savedBranches
        self.selectedBranch = savedBranches.last
        self.replaySession = replayService.makeSession(for: timeline)
        self.currentStep = .introduction

        if let lastBranch = savedBranches.last {
            refreshComparisonAndReflection(for: lastBranch)
        }
    }

    public func consequences(for event: TimelineEvent) -> [RippleConsequence] {
        consequenceEngine.evaluateConsequences(for: event)
    }

    public func createAlternativeBranch(from event: TimelineEvent, name: String? = nil) {
        errorMessage = nil
        let alternativeTitle: String
        let alternativeEffects: [DecisionEffect]

        if event.netWorthChange.isNegative {
            let savedAmount = Money(minorUnits: abs(event.netWorthChange.minorUnits), currencyCode: event.afterSnapshot.cashBalance.currencyCode)
            alternativeTitle = "Preserve \(savedAmount.formatted()) in Savings"
            alternativeEffects = [.transferCashToSavings(savedAmount)]
        } else {
            alternativeTitle = "Alternative Conservative Choice (₹500 saved)"
            alternativeEffects = event.beforeSnapshot.cashBalance >= Money(rupees: 500)
                ? [.transferCashToSavings(Money(rupees: 500))]
                : [.increaseCash(.zeroINR)]
        }

        do {
            let branch = try branchService.createBranch(
                name: name ?? "Saved Instead of \(event.selectedActionTitle)",
                parentTimelineID: originalTimeline.timelineID,
                branchingDecisionID: event.decisionID,
                startingCheckpointID: event.preCheckpointID,
                startingSnapshot: event.beforeSnapshot,
                alternativeActionTitle: alternativeTitle,
                alternativeEffects: alternativeEffects,
                world: event.world,
                existingBranches: branches
            )
            branches.append(branch)
            selectedBranch = branch
            rippleTriggerCount += 1
            refreshComparisonAndReflection(for: branch, originalEvent: event)
            currentStep = .visualization
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Runs the guided ₹1,500 example branch when exploring RIPPLE on a fresh install.
    public func runGuidedExampleBranch() {
        errorMessage = nil
        let example = ConsequenceRuleLibrary.makeGuidedExample(configuration: financialStateService.store.configuration)
        let stability = financialStateService.calculateStability(for: example.baseState).score
        let startSnapshot = FinancialStateSnapshot(state: example.baseState, stabilityScore: stability)

        let validator = FinancialValidationEngine()
        guard let originalAfterState = try? validator.applyEffects(example.originalEffects, to: example.baseState) else {
            errorMessage = "Could not simulate the guided ₹1,500 example with the current configuration."
            return
        }
        let origStability = financialStateService.calculateStability(for: originalAfterState).score
        let originalAfterSnapshot = FinancialStateSnapshot(state: originalAfterState, stabilityScore: origStability)

        // If a guided branch already exists, reuse it instead of hitting the branch limit.
        if let existing = branches.first(where: { $0.branchingDecisionID == "guided.discretionary_1500" }) {
            selectedBranch = existing
            rippleTriggerCount += 1
            let comparison = comparisonService.compare(
                primaryLabel: "Actual Path (Illustrative)",
                primarySnapshot: originalAfterSnapshot,
                alternativeLabel: "Alternative Path (\(existing.name))",
                alternativeSnapshot: existing.resultingSnapshot,
                causeDecisionTitle: example.decisionTitle
            )
            activeComparison = comparison
            activeReflection = reflectionService.buildReflection(
                decisionTitle: example.decisionTitle,
                originalActionTitle: example.originalActionTitle,
                alternativeActionTitle: existing.alternativeActionTitle,
                comparison: comparison
            )
            currentStep = .visualization
            return
        }

        do {
            let branch = try branchService.createBranch(
                name: "Saved Instead of Spent",
                parentTimelineID: TimelineService.originalTimelineID,
                branchingDecisionID: "guided.discretionary_1500",
                startingCheckpointID: "cp.guided.0",
                startingSnapshot: startSnapshot,
                alternativeActionTitle: example.alternativeActionTitle,
                alternativeEffects: example.alternativeEffects,
                world: .grow,
                existingBranches: branches
            )
            branches.append(branch)
            selectedBranch = branch
            rippleTriggerCount += 1

            let comparison = comparisonService.compare(
                primaryLabel: "Actual Path (Illustrative)",
                primarySnapshot: originalAfterSnapshot,
                alternativeLabel: "Alternative Path (\(branch.name))",
                alternativeSnapshot: branch.resultingSnapshot,
                causeDecisionTitle: example.decisionTitle
            )
            activeComparison = comparison
            activeReflection = reflectionService.buildReflection(
                decisionTitle: example.decisionTitle,
                originalActionTitle: example.originalActionTitle,
                alternativeActionTitle: example.alternativeActionTitle,
                comparison: comparison
            )
            currentStep = .visualization
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    public func selectBranch(_ branch: TimelineBranch) {
        selectedBranch = branch
        rippleTriggerCount += 1
        refreshComparisonAndReflection(for: branch)
    }

    public func deleteBranch(_ branch: TimelineBranch) {
        branches = branchService.deleteBranch(id: branch.branchID, from: branches)
        if selectedBranch?.branchID == branch.branchID {
            selectedBranch = branches.last
            if let next = selectedBranch {
                refreshComparisonAndReflection(for: next)
            } else {
                activeComparison = nil
                activeReflection = nil
            }
        }
    }

    public func stepReplayForward() {
        replaySession = replayService.stepForward(replaySession)
    }

    public func stepReplayBackward() {
        replaySession = replayService.stepBackward(replaySession)
    }

    public func restartReplay() {
        replaySession = replayService.restart(replaySession)
    }

    public func advanceStep() {
        guard let next = RippleStep(rawValue: currentStep.rawValue + 1) else { return }
        if next == .completion {
            branchService.markRippleCompleted(in: financialStateService.store)
        }
        currentStep = next
    }

    public func goToStep(_ step: RippleStep) {
        if step == .completion {
            branchService.markRippleCompleted(in: financialStateService.store)
        }
        currentStep = step
    }

    public func returnToDashboard() {
        onReturnToDashboard()
    }

    private func refreshComparisonAndReflection(
        for branch: TimelineBranch,
        originalEvent: TimelineEvent? = nil
    ) {
        // Guided example has no recorded history entry; reconstruct its illustrative spent path accurately.
        if branch.branchingDecisionID == "guided.discretionary_1500", originalEvent == nil {
            let example = ConsequenceRuleLibrary.makeGuidedExample(configuration: financialStateService.store.configuration)
            let validator = FinancialValidationEngine()
            let spentState = (try? validator.applyEffects(example.originalEffects, to: example.baseState)) ?? example.baseState
            let spentStability = financialStateService.calculateStability(for: spentState).score
            let primarySnapshot = FinancialStateSnapshot(state: spentState, stabilityScore: spentStability)

            let comparison = comparisonService.compare(
                primaryLabel: "Actual Path (Illustrative)",
                primarySnapshot: primarySnapshot,
                alternativeLabel: "Alternative Path (\(branch.name))",
                alternativeSnapshot: branch.resultingSnapshot,
                causeDecisionTitle: example.decisionTitle
            )
            activeComparison = comparison
            activeReflection = reflectionService.buildReflection(
                decisionTitle: example.decisionTitle,
                originalActionTitle: example.originalActionTitle,
                alternativeActionTitle: branch.alternativeActionTitle,
                comparison: comparison
            )
            return
        }

        let matchedEvent = originalEvent ?? originalTimeline.events.first {
            $0.decisionID == branch.branchingDecisionID
        }
        let primarySnapshot = matchedEvent?.afterSnapshot ?? branch.startingSnapshot
        let causeTitle = matchedEvent?.title ?? branch.name
        let originalAction = matchedEvent?.selectedActionTitle ?? "Original Choice"

        let comparison = comparisonService.compare(
            primaryLabel: "Actual Path",
            primarySnapshot: primarySnapshot,
            alternativeLabel: "Alternative Path (\(branch.name))",
            alternativeSnapshot: branch.resultingSnapshot,
            causeDecisionTitle: causeTitle,
            checkpointSequence: matchedEvent?.sequencePosition ?? 1
        )
        activeComparison = comparison
        activeReflection = reflectionService.buildReflection(
            decisionTitle: causeTitle,
            originalActionTitle: originalAction,
            alternativeActionTitle: branch.alternativeActionTitle,
            comparison: comparison
        )
    }
}

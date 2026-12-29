import Foundation
import Observation

/// ViewModel coordinating Module 12's Final Financial Report & Reflection experience.
///
/// Assembles read-only report snapshots from Modules 4, 8, 9, and 10 without mutating
/// financial state or decision history.
@MainActor
@Observable
public final class FinalReportViewModel {
    private let coordinator: AppCoordinator
    private let builderService: FinalReportBuilderService
    private let persistenceService: FinalReportPersistenceService
    private let branchService: TimelineBranchService

    public var selectedTab: ReportSectionTab = .balance
    public var report: FinalFinancialReport?
    public var reflectionDrafts: [String: String] = [:]
    public var savedReflectionTimestamps: [String: Date] = [:]
    public var reportHistory: [ReportHistoryRecord] = []
    public var selectedDecisionDetail: ReportDecisionEntry?
    public var selectedAlternativeID: UUID?
    public var statusMessage: String?

    public init(
        coordinator: AppCoordinator,
        builderService: FinalReportBuilderService = FinalReportBuilderService(),
        persistenceService: FinalReportPersistenceService? = nil,
        branchService: TimelineBranchService? = nil
    ) {
        self.coordinator = coordinator
        self.builderService = builderService
        self.persistenceService = persistenceService ?? FinalReportPersistenceService()
        self.branchService = branchService ?? TimelineBranchService()
        loadInitialData()
    }

    public var selectedAlternative: AlternativeOutcomeSummary? {
        guard let report else { return nil }
        if let selectedAlternativeID,
           let match = report.alternativeOutcomes.first(where: { $0.id == selectedAlternativeID }) {
            return match
        }
        return report.alternativeOutcomes.first
    }

    public func loadInitialData() {
        let reflections = persistenceService.loadReflections()
        for (promptID, response) in reflections {
            reflectionDrafts[promptID] = response.answer
            savedReflectionTimestamps[promptID] = response.updatedAt
        }
        reportHistory = persistenceService.loadHistory()
        refreshReport(saveSnapshot: false)
    }

    public func refreshReport(saveSnapshot: Bool = false) {
        let financialService = coordinator.financialStateService
        let store = coordinator.financialStore
        let currentState = financialService.currentFinancialState()
        let stability = financialService.calculateStability(for: currentState)
        let history = financialService.retrieveDecisionHistory(.all)
        let branches = branchService.loadBranches()
        let completedWorlds = store.profile.worldProgress.filter { $0.status == .completed }.count
        let sessionID = coordinator.sessionManager.currentSession?.sessionID.uuidString ?? "session.active"

        let built = builderService.buildReport(
            sessionID: sessionID,
            configuration: store.configuration,
            currentState: currentState,
            stability: stability,
            historyEntries: history,
            alternativeBranches: branches,
            worldsCompletedCount: completedWorlds,
            totalWorldsCount: max(1, store.profile.worldProgress.count)
        )
        self.report = built
        if selectedAlternativeID == nil {
            selectedAlternativeID = built.alternativeOutcomes.first?.id
        }

        if saveSnapshot {
            persistenceService.saveRecord(from: built)
            reportHistory = persistenceService.loadHistory()
            statusMessage = "Report snapshot saved to history."
        }
    }

    public func saveReflection(for promptID: String) {
        let answer = reflectionDrafts[promptID] ?? ""
        let now = Date()
        persistenceService.saveReflection(promptID: promptID, answer: answer, updatedAt: now)
        if answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            savedReflectionTimestamps.removeValue(forKey: promptID)
            statusMessage = "Reflection cleared."
        } else {
            savedReflectionTimestamps[promptID] = now
            statusMessage = "Reflection saved."
        }
    }

    public func openLearn() {
        coordinator.openRoute(.learn)
    }

    public func openRipple() {
        coordinator.openRoute(.worldRipple)
    }

    public func openPerformance() {
        coordinator.openRoute(.performance)
    }

    public func openWorld(_ world: WorldIdentifier) {
        coordinator.openRoute(world.route)
    }
}

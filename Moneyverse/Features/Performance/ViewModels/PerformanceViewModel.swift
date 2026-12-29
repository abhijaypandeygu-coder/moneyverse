import Foundation
import Observation

public enum PerformanceTab: Int, Equatable, CaseIterable, Sendable {
    case overview = 0
    case scores = 1
    case achievements = 2
    case progress = 3
    case finalReport = 4

    public var title: String {
        switch self {
        case .overview: return "Overview"
        case .scores: return "Scores"
        case .achievements: return "Badges"
        case .progress: return "Progress"
        case .finalReport: return "Report"
        }
    }
}

/// Master ViewModel for Module 10 aggregating real recorded evidence from Modules 1-9.
@MainActor
@Observable
public final class PerformanceViewModel {
    public var selectedTab: PerformanceTab = .overview
    public var selectedAchievementCategory: AchievementCategory?

    public private(set) var report: FinalEvaluationReport
    public private(set) var achievements: [AchievementState]
    public private(set) var milestoneEvents: [MilestoneEvent]

    private let financialStateService: FinancialStateService
    private let persistenceService: PerformancePersistenceService
    private let surviveService: SurviveProgressService
    private let detectService: InvestigationService
    private let growService: SavingsService
    private let rippleService: TimelineBranchService
    private let learnService: LearningProgressService

    public init(
        financialStateService: FinancialStateService,
        persistenceService: PerformancePersistenceService? = nil,
        surviveService: SurviveProgressService? = nil,
        detectService: InvestigationService? = nil,
        growService: SavingsService? = nil,
        rippleService: TimelineBranchService? = nil,
        learnService: LearningProgressService? = nil
    ) {
        let resolvedPersistence = persistenceService ?? PerformancePersistenceService()
        let resolvedSurvive = surviveService ?? SurviveProgressService()
        let resolvedDetect = detectService ?? InvestigationService()
        let resolvedGrow = growService ?? SavingsService()
        let resolvedRipple = rippleService ?? TimelineBranchService()
        let resolvedLearn = learnService ?? LearningProgressService()

        self.financialStateService = financialStateService
        self.persistenceService = resolvedPersistence
        self.surviveService = resolvedSurvive
        self.detectService = resolvedDetect
        self.growService = resolvedGrow
        self.rippleService = resolvedRipple
        self.learnService = resolvedLearn

        let evaluated = Self.computeEvaluation(
            financialStateService: financialStateService,
            persistenceService: resolvedPersistence,
            surviveService: resolvedSurvive,
            detectService: resolvedDetect,
            growService: resolvedGrow,
            rippleService: resolvedRipple,
            learnService: resolvedLearn
        )
        self.report = evaluated.report
        self.achievements = evaluated.achievements
        self.milestoneEvents = evaluated.events
    }

    public var filteredAchievements: [AchievementState] {
        guard let selectedAchievementCategory else { return achievements }
        return achievements.filter { $0.definition.category == selectedAchievementCategory }
    }

    public func refresh() {
        let evaluated = Self.computeEvaluation(
            financialStateService: financialStateService,
            persistenceService: persistenceService,
            surviveService: surviveService,
            detectService: detectService,
            growService: growService,
            rippleService: rippleService,
            learnService: learnService
        )
        self.report = evaluated.report
        self.achievements = evaluated.achievements
        self.milestoneEvents = evaluated.events
    }

    private static func computeEvaluation(
        financialStateService: FinancialStateService,
        persistenceService: PerformancePersistenceService,
        surviveService: SurviveProgressService,
        detectService: InvestigationService,
        growService: SavingsService,
        rippleService: TimelineBranchService,
        learnService: LearningProgressService
    ) -> (report: FinalEvaluationReport, achievements: [AchievementState], events: [MilestoneEvent]) {
        let profile = financialStateService.store.profile
        let stabilityModel = financialStateService.calculateStability()
        let historyEntries = financialStateService.retrieveDecisionHistory()
        let surviveSnapshot = surviveService.loadProgress()
        let detectSessions = Array(detectService.loadSessions().values)
        let savingsHistory = growService.loadHistory()
        let rippleBranches = rippleService.loadBranches()
        let lessonRecords = learnService.loadLessonRecords()

        let stabilityScore = StabilityEvaluationAdapter().evaluate(stability: stabilityModel)
        let awarenessScore = AwarenessEvaluationEngine().evaluate(sessions: detectSessions)
        let planningScore = PlanningEvaluationEngine().evaluate(
            profile: profile,
            surviveSnapshot: surviveSnapshot,
            savingsAllocationsCount: savingsHistory.count,
            rippleBranchesCount: rippleBranches.count,
            historyEntries: historyEntries
        )

        let completedLessons = lessonRecords.values.filter {
            $0.status == .completed || $0.status == .revisited
        }.count
        let totalLessons = LessonLibrary.allLessons.count

        var moduleProgress: [ModuleEvaluationProgress] = profile.worldProgress.map { wp in
            ModuleEvaluationProgress(
                id: wp.world.rawValue,
                title: wp.world.title,
                systemImage: wp.world.systemImage,
                completedCount: wp.completedScenarios,
                totalCount: wp.totalScenarios,
                status: wp.status
            )
        }
        moduleProgress.append(
            ModuleEvaluationProgress(
                id: "learn",
                title: "LEARN",
                systemImage: "book.pages.fill",
                completedCount: completedLessons,
                totalCount: totalLessons,
                status: completedLessons >= totalLessons ? .completed : (completedLessons > 0 ? .inProgress : .notStarted)
            )
        )

        let completedWorlds = Set(profile.worldProgress.filter { $0.status == .completed }.map(\.world))
        let completedDetectCount = detectSessions.filter { $0.status == .completed }.count
        let safeDetectCount = detectSessions.filter { $0.status == .completed && ($0.selectedResponse?.isSafeAction ?? false) }.count

        let input = AchievementEngine.EvaluationInput(
            hasBudgetPlan: surviveSnapshot?.budgetPlan?.isCommitted == true,
            hasReachedEmergencyTarget: profile.financialState.savings >= financialStateService.store.configuration.emergencyReserveTarget,
            savingsAllocationsCount: savingsHistory.count,
            stabilityScore: stabilityModel.score,
            completedDetectCount: completedDetectCount,
            safeDetectCount: safeDetectCount,
            totalDecisionsCount: historyEntries.count,
            rippleBranchesCount: rippleBranches.count,
            completedLessonsCount: completedLessons,
            completedWorlds: completedWorlds
        )

        let prevUnlocked = persistenceService.loadUnlockedDates()
        let prevEvents = persistenceService.loadMilestoneEvents()
        let achievementResult = AchievementEngine().evaluate(
            input: input,
            previouslyUnlocked: prevUnlocked,
            existingEvents: prevEvents
        )
        persistenceService.saveUnlockedDates(achievementResult.updatedUnlocked)
        persistenceService.saveMilestoneEvents(achievementResult.updatedEvents)

        let report = FinalEvaluationEngine().buildReport(
            stability: stabilityScore,
            awareness: awarenessScore,
            planning: planningScore,
            moduleProgress: moduleProgress,
            achievements: achievementResult.states
        )

        return (report, achievementResult.states, achievementResult.updatedEvents)
    }
}

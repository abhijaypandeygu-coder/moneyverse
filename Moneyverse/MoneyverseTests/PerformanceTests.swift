import XCTest
@testable import moneyverse

@MainActor
final class PerformanceTests: XCTestCase {
    private var suiteName: String!
    private var userDefaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "com.moneyverse.tests.performance.\(UUID().uuidString)"
        userDefaults = UserDefaults(suiteName: suiteName)
        userDefaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        userDefaults.removePersistentDomain(forName: suiteName)
        userDefaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testMissingScoresAreReportedUnavailableNotZero() {
        let awareness = AwarenessEvaluationEngine().evaluate(sessions: [])
        XCTAssertNil(awareness.score)
        XCTAssertNotNil(awareness.unavailableReason)

        let planning = PlanningEvaluationEngine().evaluate(
            profile: FinancialProfile.initial(),
            surviveSnapshot: nil,
            savingsAllocationsCount: 0,
            rippleBranchesCount: 0,
            historyEntries: []
        )
        XCTAssertNil(planning.score)
        XCTAssertNotNil(planning.unavailableReason)

        let stability = StabilityEvaluationAdapter().evaluate(
            stability: StabilityEngine().evaluate(state: FinancialState.initial())
        )
        let report = FinalEvaluationEngine().buildReport(
            stability: stability,
            awareness: awareness,
            planning: planning,
            moduleProgress: [],
            achievements: []
        )
        XCTAssertNil(report.overallIndex)
        XCTAssertFalse(report.isComplete)
        XCTAssertEqual(report.missingDimensions, ["Awareness", "Planning"])
    }

    func testCompleteWeightedOverallPerformanceIndex() {
        let stability = EvaluatedScore(
            title: "Stability Score",
            score: 80,
            previousScore: nil,
            classification: "Stable",
            indicators: [],
            strongestFactor: nil,
            weakestFactor: nil,
            summaryExplanation: "",
            unavailableReason: nil
        )
        let awareness = EvaluatedScore(
            title: "Awareness Score",
            score: 90,
            previousScore: nil,
            classification: "Highly Alert",
            indicators: [],
            strongestFactor: nil,
            weakestFactor: nil,
            summaryExplanation: "",
            unavailableReason: nil
        )
        let planning = EvaluatedScore(
            title: "Planning Score",
            score: 80,
            previousScore: nil,
            classification: "Strong Planner",
            indicators: [],
            strongestFactor: nil,
            weakestFactor: nil,
            summaryExplanation: "",
            unavailableReason: nil
        )

        // 80 * 0.35 + 90 * 0.30 + 80 * 0.35 = 28 + 27 + 28 = 83
        let report = FinalEvaluationEngine().buildReport(
            stability: stability,
            awareness: awareness,
            planning: planning,
            moduleProgress: [],
            achievements: []
        )
        XCTAssertTrue(report.isComplete)
        XCTAssertEqual(report.overallIndex, 83)
        XCTAssertEqual(report.strengths.count, 3)
    }

    func testAchievementEngineUnlocksOnceAndPreventsDuplicates() {
        let engine = AchievementEngine()
        let input = AchievementEngine.EvaluationInput(
            hasBudgetPlan: true,
            hasReachedEmergencyTarget: true,
            savingsAllocationsCount: 1,
            stabilityScore: 85,
            completedDetectCount: 1,
            safeDetectCount: 1,
            totalDecisionsCount: 5,
            rippleBranchesCount: 1,
            completedLessonsCount: 1,
            completedWorlds: [.survive]
        )

        let first = engine.evaluate(input: input, previouslyUnlocked: [:], existingEvents: [])
        XCTAssertTrue(first.states.first(where: { $0.id == "ach.first_budget" })?.status == .unlocked)
        XCTAssertTrue(first.states.first(where: { $0.id == "ach.first_detection" })?.status == .unlocked)
        XCTAssertTrue(first.states.first(where: { $0.id == "ach.world_survive" })?.status == .unlocked)

        let eventCountAfterFirst = first.updatedEvents.count
        let second = engine.evaluate(
            input: input,
            previouslyUnlocked: first.updatedUnlocked,
            existingEvents: first.updatedEvents
        )
        XCTAssertEqual(second.updatedEvents.count, eventCountAfterFirst)
    }

    func testPerformancePersistenceRoundTrip() {
        let service = PerformancePersistenceService(userDefaults: userDefaults)
        let now = Date()
        service.saveUnlockedDates(["ach.first_budget": now])
        service.saveMilestoneEvents([
            MilestoneEvent(
                id: "m1",
                title: "First Budget",
                description: "Completed first budget",
                category: "Financial",
                relatedModule: "SURVIVE",
                timestamp: now
            )
        ])

        let reloaded = PerformancePersistenceService(userDefaults: userDefaults)
        XCTAssertNotNil(reloaded.loadUnlockedDates()["ach.first_budget"])
        XCTAssertEqual(reloaded.loadMilestoneEvents().count, 1)
    }
}

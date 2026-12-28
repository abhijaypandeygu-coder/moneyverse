import XCTest
@testable import moneyverse

@MainActor
final class LearnTests: XCTestCase {
    private var suiteName: String!
    private var userDefaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "com.moneyverse.tests.learn.\(UUID().uuidString)"
        userDefaults = UserDefaults(suiteName: suiteName)
        userDefaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        userDefaults.removePersistentDomain(forName: suiteName)
        userDefaults = nil
        suiteName = nil
        super.tearDown()
    }

    private func makeService() -> FinancialStateService {
        let store = FinancialSimulationStore(
            persistence: UserDefaultsFinancialProfilePersistence(userDefaults: userDefaults)
        )
        let historyStore = DecisionHistoryStore(
            repository: UserDefaultsDecisionHistoryRepository(userDefaults: userDefaults)
        )
        return FinancialStateService(store: store, historyStore: historyStore)
    }

    func testLessonLifecycleOpeningDoesNotCompleteAndPersists() {
        let progressService = LearningProgressService(userDefaults: userDefaults)
        let lessonID = "lesson.emergency_fund"

        let opened = progressService.markLessonOpened(lessonID)
        XCTAssertEqual(opened.status, .inProgress)
        XCTAssertNil(opened.completedAt)

        let completed = progressService.markLessonCompleted(lessonID)
        XCTAssertEqual(completed.status, .completed)
        XCTAssertNotNil(completed.completedAt)

        let revisited = progressService.markLessonOpened(lessonID)
        XCTAssertEqual(revisited.status, .revisited)
        XCTAssertEqual(revisited.revisitCount, 1)

        // Persists across relaunch
        let relaunched = LearningProgressService(userDefaults: userDefaults)
        XCTAssertEqual(relaunched.loadLessonRecords()[lessonID]?.status, .revisited)
    }

    func testConceptSearchFilteringAndRelatedConcepts() {
        let service = ConceptLibraryService()
        let upiResults = service.search(query: "UPI", category: .financialSafety)
        XCTAssertEqual(upiResults.count, 1)
        XCTAssertEqual(upiResults.first?.id, "concept.upi")

        if let inflation = FinancialConceptLibrary.concept(withID: "concept.inflation") {
            let related = service.relatedConcepts(for: inflation)
            XCTAssertTrue(related.contains(where: { $0.id == "concept.purchasing_power" }))
        } else {
            XCTFail("Expected inflation concept")
        }
    }

    func testRecommendationsAndReflectionReflectRealDecisionHistory() throws {
        let financialService = makeService()
        let progressService = LearningProgressService(userDefaults: userDefaults)

        // Insufficient data initially
        let emptyReflection = PersonalizedReflectionService().buildSummary(from: [])
        XCTAssertFalse(emptyReflection.hasSufficientData)
        XCTAssertTrue(emptyReflection.patterns.isEmpty)

        // Record two spending decisions in SURVIVE
        financialService.decisionEngine.register(SurviveScenarioData.foodDecision)
        financialService.decisionEngine.register(SurviveScenarioData.discretionaryAccessoryDecision)
        try financialService.executeDecision(
            DecisionExecutionRequest(decisionID: SurviveScenarioData.foodDecision.decisionID, optionID: "convenience_delivery")
        )
        try financialService.executeDecision(
            DecisionExecutionRequest(decisionID: SurviveScenarioData.discretionaryAccessoryDecision.decisionID, optionID: "purchase_now")
        )

        let vm = LearnViewModel(
            financialStateService: financialService,
            progressService: progressService
        )
        XCTAssertTrue(vm.reflectionSummary.hasSufficientData)
        XCTAssertTrue(vm.reflectionSummary.patterns.contains(where: { $0.id == "pattern.survive_spending" }))
        XCTAssertTrue(vm.recommendations.contains(where: { $0.lessonID == "lesson.needs_vs_wants" }))
        XCTAssertEqual(vm.contextualFeedbacks.count, 2)

        // Completing a recommended lesson removes it from active recommendations
        if let lesson = LessonLibrary.lesson(withID: "lesson.needs_vs_wants") {
            vm.completeLesson(lesson)
            XCTAssertFalse(vm.recommendations.contains(where: { $0.lessonID == "lesson.needs_vs_wants" }))
        }
    }
}

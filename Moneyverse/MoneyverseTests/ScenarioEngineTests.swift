import XCTest
@testable import moneyverse

@MainActor
final class ScenarioEngineTests: XCTestCase {
    private var suiteName: String!
    private var userDefaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "com.moneyverse.tests.scenario.\(UUID().uuidString)"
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

    func testAllCatalogScenariosPassIntegrityValidation() {
        let validator = ScenarioValidator()
        for scenario in ScenarioCatalog.scenarios {
            let issues = validator.validate(scenario: scenario)
            XCTAssertTrue(issues.isEmpty, "Unexpected validation issues in \(scenario.id): \(issues)")
        }
    }

    func testValidatorDetectsBrokenDestinationsAndDeadEnds() {
        let broken = NarrativeScenario(
            id: "broken.story",
            title: "Broken",
            summary: "Invalid graph",
            world: .survive,
            category: .budgeting,
            difficulty: .beginner,
            version: 1,
            metadata: NarrativeScenarioMetadata(estimatedMinutes: 1, learningObjectives: []),
            characterIDs: ["char.missing"],
            entryEventID: "ev.start",
            events: [
                NarrativeEvent(id: "ev.start", type: .introduction, title: "Start", bodyTemplate: "Hi", nextEventID: "ev.missing"),
                NarrativeEvent(id: "ev.dead", type: .dialogue, title: "Dead", bodyTemplate: "Oops")
            ]
        )
        let issues = ScenarioValidator().validate(scenario: broken)
        XCTAssertTrue(issues.contains(.missingCharacter(scenarioID: "broken.story", characterID: "char.missing")))
        XCTAssertTrue(issues.contains(.invalidDestination(scenarioID: "broken.story", sourceEventID: "ev.start", destinationID: "ev.missing")))
        XCTAssertTrue(issues.contains(.deadEndEvent(scenarioID: "broken.story", eventID: "ev.dead")))
    }

    func testNarrativeTemplateSubstitutionFormatsIndianCurrency() {
        let engine = NarrativeEngine()
        let state = FinancialState(
            availableCash: Money(rupees: 8_500),
            savings: Money(rupees: 1_500),
            debt: .zeroINR,
            income: .zeroINR,
            expenses: .zeroINR
        )
        let rendered = engine.render(
            template: "Cash {remainingCash}, Savings {savingsBalance}, Score {currentScore}/100",
            state: state,
            stabilityScore: 72
        )
        XCTAssertEqual(rendered, "Cash ₹8,500, Savings ₹1,500, Score 72/100")
    }

    func testBranchingProgressionUnlockAndModule4Execution() {
        let financialService = makeService()
        let sessionService = ScenarioSessionService(userDefaults: userDefaults)
        let vm = ScenarioHubViewModel(
            financialStateService: financialService,
            sessionService: sessionService
        )

        let first = ScenarioCatalog.firstTenThousandStory
        let advanced = ScenarioCatalog.compoundingCrossroadsStory

        // Advanced story is locked until first story is completed
        XCTAssertEqual(vm.status(for: first), .available)
        XCTAssertEqual(vm.status(for: advanced), .locked)

        vm.startOrResumeScenario(first)
        XCTAssertEqual(vm.currentEvent?.id, "ev.10k.intro")

        // Advance intro -> Maya's decision
        vm.advanceLinearEvent()
        XCTAssertEqual(vm.currentEvent?.id, "ev.10k.maya_invite")

        // Choose save ₹1,500 branch -> executes via Module 4
        guard let saveChoice = vm.currentEvent?.choices.first(where: { $0.id == "choice.10k.save" }) else {
            return XCTFail("Expected save choice")
        }
        vm.selectChoice(saveChoice)
        XCTAssertEqual(financialService.currentFinancialState().availableCash, Money(rupees: 8_500))
        XCTAssertEqual(financialService.currentFinancialState().savings, Money(rupees: 1_500))
        XCTAssertEqual(vm.currentEvent?.id, "ev.10k.shock_prepared")

        // Advance consequence -> completion
        vm.advanceLinearEvent()
        XCTAssertEqual(vm.status(for: first), .completed)
        XCTAssertEqual(vm.status(for: advanced), .available)

        // Verify persistence across relaunch
        let relaunched = ScenarioHubViewModel(
            financialStateService: financialService,
            sessionService: sessionService
        )
        XCTAssertEqual(relaunched.status(for: first), .completed)
        XCTAssertEqual(relaunched.status(for: advanced), .available)
    }
}

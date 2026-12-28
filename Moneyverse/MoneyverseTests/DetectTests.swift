import XCTest
@testable import moneyverse

@MainActor
final class DetectTests: XCTestCase {
    private var suiteName: String!
    private var userDefaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "com.moneyverse.tests.detect.\(UUID().uuidString)"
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

    // MARK: - Message System & Scenario Progression

    func testScenarioLibraryCoversAllChannelsAndDifficultyLevels() {
        let messages = DetectScenarioLibrary.allMessages
        XCTAssertEqual(messages.count, 5)
        XCTAssertEqual(messages.map(\.difficulty), [.recognise, .investigate, .differentiate, .decide, .master])
        XCTAssertTrue(messages.contains(where: { $0.channel == .sms }))
        XCTAssertTrue(messages.contains(where: { $0.channel == .upiRequest }))
        XCTAssertTrue(messages.contains(where: { $0.channel == .email }))
        XCTAssertTrue(messages.contains(where: { $0.channel == .rewardOffer }))
    }

    // MARK: - Evidence Investigation

    func testEvidenceEvaluationScoresRelevantAndPenalizesIrrelevant() {
        let service = EvidenceEvaluationService()
        let message = DetectScenarioLibrary.level1KycPhishingSMS

        let full = service.evaluate(
            collectedIDs: ["ev.kyc.sender", "ev.kyc.link", "ev.kyc.urgency"],
            inspectedIDs: ["ev.kyc.sender", "ev.kyc.link", "ev.kyc.urgency"],
            message: message
        )
        XCTAssertEqual(full.relevantFound, 3)
        XCTAssertEqual(full.score, 25)

        let withIrrelevant = service.evaluate(
            collectedIDs: ["ev.kyc.sender", "ev.kyc.link", "ev.kyc.urgency", "ev.kyc.time"],
            inspectedIDs: ["ev.kyc.sender", "ev.kyc.link", "ev.kyc.urgency", "ev.kyc.time"],
            message: message
        )
        XCTAssertEqual(withIrrelevant.irrelevantSelected, 1)
        XCTAssertEqual(withIrrelevant.score, 22)
    }

    // MARK: - Scam Identification

    func testScamIdentificationExactMultiPatternAndLegitimate() {
        let service = ScamIdentificationService()

        let multi = service.evaluate(
            selected: [.fakeInvestment, .lotteryReward, .impersonation],
            expected: DetectScenarioLibrary.level5MasterInvestmentRewardEmail.expectedCategories
        )
        XCTAssertTrue(multi.isExactMatch)
        XCTAssertEqual(multi.score, 35)

        let legit = service.evaluate(
            selected: [.appearsLegitimate],
            expected: DetectScenarioLibrary.level3LegitimateBankNotice.expectedCategories
        )
        XCTAssertTrue(legit.isExactMatch)
        XCTAssertEqual(legit.score, 35)

        let wrong = service.evaluate(
            selected: [.appearsLegitimate],
            expected: [.phishing, .impersonation]
        )
        XCTAssertFalse(wrong.isExactMatch)
        XCTAssertEqual(wrong.score, 0)
    }

    // MARK: - Decision System, Risk Explanation, Awareness Score & Integration

    func testCompleteInvestigationUpdatesModule4HistoryModule3ProgressAndPersists() {
        let financialService = makeService()
        let investigationService = InvestigationService(userDefaults: userDefaults)
        let vm = DetectViewModel(
            financialStateService: financialService,
            investigationService: investigationService,
            onReturnToDashboard: {}
        )

        let kycMessage = DetectScenarioLibrary.level1KycPhishingSMS
        vm.openMessage(kycMessage)

        guard let invVM = vm.activeInvestigation else {
            return XCTFail("Expected active InvestigationViewModel")
        }

        // Inspect & collect relevant evidence
        for item in kycMessage.evidence where item.relevance == .relevant {
            invVM.inspectEvidence(item)
            invVM.toggleCollectEvidence(item)
        }
        invVM.advanceToClassification()
        invVM.toggleCategory(.phishing)
        invVM.toggleCategory(.impersonation)
        invVM.advanceToDecision()
        invVM.selectResponse(.reportOrBlock)
        invVM.submitInvestigation(priorCompletedCount: vm.completedCount)

        XCTAssertEqual(invVM.currentStep, .resultExplanation)
        XCTAssertTrue(invVM.result?.isClassificationCorrect ?? false)
        XCTAssertTrue(invVM.result?.isSafeResponse ?? false)
        XCTAssertEqual(invVM.result?.awarenessScore.overall, 98) // 35 + 25 + 30 + 8
        XCTAssertEqual(invVM.result?.awarenessScore.tier, .highlyAlert)
        XCTAssertEqual(financialService.currentFinancialState().availableCash, Money(rupees: 10_000))
        XCTAssertEqual(financialService.retrieveDecisionHistory(DecisionHistoryQuery(world: .detect)).count, 1)

        // Verify persistence across relaunch
        let relaunchedVM = DetectViewModel(
            financialStateService: financialService,
            investigationService: investigationService,
            onReturnToDashboard: {}
        )
        XCTAssertEqual(relaunchedVM.completedCount, 1)
        XCTAssertEqual(relaunchedVM.session(for: kycMessage).status, .completed)
    }

    func testUnsafeResponseSimulatesHypotheticalLossThroughModule4() {
        let financialService = makeService()
        let investigationService = InvestigationService(userDefaults: userDefaults)
        let vm = DetectViewModel(
            financialStateService: financialService,
            investigationService: investigationService,
            onReturnToDashboard: {}
        )

        let upiMessage = DetectScenarioLibrary.level2UpiRefundScam
        vm.openMessage(upiMessage)

        guard let invVM = vm.activeInvestigation else {
            return XCTFail("Expected active InvestigationViewModel")
        }

        invVM.toggleCategory(.paymentLink)
        invVM.selectResponse(.unsafeEngage)
        invVM.submitInvestigation(priorCompletedCount: vm.completedCount)

        XCTAssertFalse(invVM.result?.isSafeResponse ?? true)
        XCTAssertEqual(invVM.result?.financialOutcome?.netWorthChange, Money(rupees: -2_400))
        XCTAssertEqual(financialService.currentFinancialState().availableCash, Money(rupees: 7_600))
    }
}

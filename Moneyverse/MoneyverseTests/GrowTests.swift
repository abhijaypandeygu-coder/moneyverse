import XCTest
@testable import moneyverse

@MainActor
final class GrowTests: XCTestCase {
    private var suiteName: String!
    private var userDefaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "com.moneyverse.tests.grow.\(UUID().uuidString)"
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

    // MARK: - Savings System

    func testSavingsAllocationPreservesNetWorthAndRejectsOverdraft() {
        let financialService = makeService()
        let savingsService = SavingsService(userDefaults: userDefaults)
        let vm = SavingsViewModel(
            financialStateService: financialService,
            savingsService: savingsService
        )

        vm.selectedAmountRupees = 3_000
        vm.confirmAllocation()

        XCTAssertNil(vm.errorMessage)
        XCTAssertEqual(vm.currentState.availableCash, Money(rupees: 7_000))
        XCTAssertEqual(vm.currentState.savings, Money(rupees: 3_000))
        XCTAssertEqual(vm.currentState.totalAssets, Money(rupees: 10_000))
        XCTAssertEqual(vm.currentState.netWorth, Money(rupees: 10_000))
        XCTAssertEqual(vm.allocationHistory.count, 1)

        // Exceeding remaining cash is rejected cleanly
        vm.selectedAmountRupees = 20_000
        vm.confirmAllocation()
        XCTAssertNotNil(vm.errorMessage)
        XCTAssertEqual(vm.currentState.savings, Money(rupees: 3_000))
    }

    // MARK: - Compound Interest

    func testSimpleVsCompoundInterestAcrossFrequenciesAndEdgeCases() {
        let calculator = CompoundInterestCalculator()

        // 10,000 at 10% for 2 years:
        // Simple = 12,000; Annual Compound = 12,100
        let annual = calculator.compare(
            configuration: InterestConfiguration(
                principal: Money(rupees: 10_000),
                annualRatePercent: 10,
                years: 2,
                compoundingFrequency: .annually
            )
        )
        XCTAssertEqual(annual.simpleFinalBalance, Money(rupees: 12_000))
        XCTAssertEqual(annual.compoundFinalBalance, Money(rupees: 12_100))
        XCTAssertEqual(annual.differenceInBalance, Money(rupees: 100))

        // Higher compounding frequencies yield higher effective balances
        let monthly = calculator.compare(
            configuration: InterestConfiguration(
                principal: Money(rupees: 10_000),
                annualRatePercent: 10,
                years: 2,
                compoundingFrequency: .monthly
            )
        )
        let daily = calculator.compare(
            configuration: InterestConfiguration(
                principal: Money(rupees: 10_000),
                annualRatePercent: 10,
                years: 2,
                compoundingFrequency: .daily
            )
        )
        XCTAssertGreaterThan(monthly.compoundFinalBalance, annual.compoundFinalBalance)
        XCTAssertGreaterThan(daily.compoundFinalBalance, monthly.compoundFinalBalance)

        // Zero interest & zero duration edge cases
        let zeroRate = calculator.compare(
            configuration: InterestConfiguration(principal: Money(rupees: 5_000), annualRatePercent: 0, years: 5)
        )
        XCTAssertEqual(zeroRate.compoundFinalBalance, Money(rupees: 5_000))
        XCTAssertEqual(zeroRate.compoundInterestEarned, .zeroINR)

        let zeroYears = calculator.compare(
            configuration: InterestConfiguration(principal: Money(rupees: 5_000), annualRatePercent: 8, years: 0)
        )
        XCTAssertEqual(zeroYears.compoundFinalBalance, Money(rupees: 5_000))
    }

    // MARK: - Investment Timeline & Contribution Timing

    func testInvestmentTimelineOrdinaryVsBeginningOfPeriodAndZeroRate() {
        let projectionService = InvestmentProjectionService()

        let endOfPeriod = projectionService.project(
            configuration: ContributionConfiguration(
                initialInvestment: Money(rupees: 5_000),
                periodicContribution: Money(rupees: 1_000),
                contributionFrequency: .monthly,
                contributionTiming: .endOfPeriod,
                years: 5,
                illustrativeAnnualReturnPercent: 8,
                compoundingFrequency: .monthly,
                annualInflationPercent: 4
            )
        )
        let beginningOfPeriod = projectionService.project(
            configuration: ContributionConfiguration(
                initialInvestment: Money(rupees: 5_000),
                periodicContribution: Money(rupees: 1_000),
                contributionFrequency: .monthly,
                contributionTiming: .beginningOfPeriod,
                years: 5,
                illustrativeAnnualReturnPercent: 8,
                compoundingFrequency: .monthly,
                annualInflationPercent: 4
            )
        )

        XCTAssertEqual(endOfPeriod.totalContributions, Money(rupees: 60_000))
        XCTAssertGreaterThan(endOfPeriod.totalGrowthEarned, .zeroINR)
        XCTAssertGreaterThan(beginningOfPeriod.finalNominalBalance, endOfPeriod.finalNominalBalance)
        XCTAssertLessThan(endOfPeriod.finalRealBalance, endOfPeriod.finalNominalBalance)
        XCTAssertEqual(endOfPeriod.dataPoints.count, 6) // Year 0..5

        // Zero return rate avoids division by zero
        let zeroReturn = projectionService.project(
            configuration: ContributionConfiguration(
                initialInvestment: Money(rupees: 5_000),
                periodicContribution: Money(rupees: 1_000),
                contributionFrequency: .monthly,
                years: 2,
                illustrativeAnnualReturnPercent: 0,
                annualInflationPercent: 0
            )
        )
        XCTAssertEqual(zeroReturn.finalNominalBalance, Money(rupees: 29_000))
    }

    // MARK: - Inflation Simulator

    func testInflationPurchasingPowerAndNegativeRealReturn() {
        let inflationService = InflationCalculationService()
        let result = inflationService.evaluate(
            configuration: InflationConfiguration(
                presentAmount: Money(rupees: 10_000),
                annualInflationPercent: 6,
                years: 5,
                nominalReturnPercent: 4
            )
        )

        XCTAssertGreaterThan(result.futureBasketCost, Money(rupees: 10_000))
        XCTAssertLessThan(result.purchasingPowerInTodayMoney, Money(rupees: 10_000))
        XCTAssertTrue(result.losesPurchasingPower)
        XCTAssertLessThan(result.realGrownAmount, Money(rupees: 10_000))
    }

    // MARK: - Scenario Comparison & World Completion

    func testScenarioComparisonAndGrowCompletionUpdatesModule3() {
        let comparisonService = ScenarioComparisonService()
        let comparison = comparisonService.compare(
            scenarioA: GrowthPresets.defaultScenarioA,
            scenarioB: GrowthPresets.defaultScenarioB
        )
        XCTAssertGreaterThan(comparison.nominalDifference, .zeroINR)
        XCTAssertEqual(comparison.differingParameters, ["Periodic Contribution"])

        let financialService = makeService()
        let savingsService = SavingsService(userDefaults: userDefaults)
        let growVM = GrowViewModel(
            financialStateService: financialService,
            savingsService: savingsService,
            onReturnToDashboard: {}
        )
        growVM.goToStep(.completion)

        let growProgress = financialService.store.profile.worldProgress.first(where: { $0.world == .grow })
        XCTAssertEqual(growProgress?.status, .completed)
    }
}

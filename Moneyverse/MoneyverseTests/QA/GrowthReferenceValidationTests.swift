import XCTest
@testable import moneyverse

/// Submodule 14.3 — Independent Reference Validation for GROW Interest & Inflation Engines.
final class GrowthReferenceValidationTests: XCTestCase {
    private let interestCalculator = CompoundInterestCalculator()
    private let inflationService = InflationCalculationService()

    func testSimpleVsCompoundReferenceValuesAnnual() {
        // Reference: P = ₹10,000, r = 10%, t = 2 years, annual compounding
        // Simple: 10,000 * (1 + 0.10 * 2) = ₹12,000.00
        // Compound: 10,000 * (1.10)^2 = ₹12,100.00
        let config = InterestConfiguration(
            principal: Money(rupees: 10_000),
            annualRatePercent: 10,
            years: 2,
            compoundingFrequency: .annually
        )
        let result = interestCalculator.compare(configuration: config)

        XCTAssertEqual(result.simpleFinalBalance, Money(rupees: 12_000))
        XCTAssertEqual(result.simpleInterestEarned, Money(rupees: 2_000))
        XCTAssertEqual(result.compoundFinalBalance, Money(rupees: 12_100))
        XCTAssertEqual(result.compoundInterestEarned, Money(rupees: 2_100))
        XCTAssertEqual(result.differenceInBalance, Money(rupees: 100))
    }

    func testHigherCompoundingFrequencyIncreasesBalance() {
        let annual = interestCalculator.compare(configuration: InterestConfiguration(
            principal: Money(rupees: 10_000), annualRatePercent: 8, years: 10, compoundingFrequency: .annually
        ))
        let quarterly = interestCalculator.compare(configuration: InterestConfiguration(
            principal: Money(rupees: 10_000), annualRatePercent: 8, years: 10, compoundingFrequency: .quarterly
        ))
        let monthly = interestCalculator.compare(configuration: InterestConfiguration(
            principal: Money(rupees: 10_000), annualRatePercent: 8, years: 10, compoundingFrequency: .monthly
        ))
        let daily = interestCalculator.compare(configuration: InterestConfiguration(
            principal: Money(rupees: 10_000), annualRatePercent: 8, years: 10, compoundingFrequency: .daily
        ))

        XCTAssertLessThan(annual.compoundFinalBalance, quarterly.compoundFinalBalance)
        XCTAssertLessThan(quarterly.compoundFinalBalance, monthly.compoundFinalBalance)
        XCTAssertLessThan(monthly.compoundFinalBalance, daily.compoundFinalBalance)
    }

    func testZeroBoundaryConditions() {
        let zeroPrincipal = interestCalculator.compare(configuration: InterestConfiguration(
            principal: .zeroINR, annualRatePercent: 10, years: 5, compoundingFrequency: .monthly
        ))
        XCTAssertEqual(zeroPrincipal.compoundFinalBalance, .zeroINR)
        XCTAssertEqual(zeroPrincipal.compoundInterestEarned, .zeroINR)

        let zeroRate = interestCalculator.compare(configuration: InterestConfiguration(
            principal: Money(rupees: 10_000), annualRatePercent: 0, years: 5, compoundingFrequency: .monthly
        ))
        XCTAssertEqual(zeroRate.compoundFinalBalance, Money(rupees: 10_000))
        XCTAssertEqual(zeroRate.compoundInterestEarned, .zeroINR)

        let zeroYears = interestCalculator.compare(configuration: InterestConfiguration(
            principal: Money(rupees: 10_000), annualRatePercent: 10, years: 0, compoundingFrequency: .monthly
        ))
        XCTAssertEqual(zeroYears.compoundFinalBalance, Money(rupees: 10_000))
        XCTAssertEqual(zeroYears.compoundInterestEarned, .zeroINR)
    }

    func testInflationPurchasingPowerAndNegativeRealReturn() {
        // P = ₹10,000, inflation = 6%, nominal = 4%, years = 5 -> loses real purchasing power.
        let config = InflationConfiguration(
            presentAmount: Money(rupees: 10_000),
            annualInflationPercent: 6,
            years: 5,
            nominalReturnPercent: 4
        )
        let result = inflationService.evaluate(configuration: config)

        XCTAssertTrue(result.losesPurchasingPower)
        XCTAssertGreaterThan(result.nominalGrownAmount, result.presentAmount)
        XCTAssertLessThan(result.realGrownAmount, result.presentAmount)
        XCTAssertLessThan(result.purchasingPowerInTodayMoney, result.presentAmount)
        XCTAssertGreaterThan(result.futureBasketCost, result.presentAmount)
    }

    func testGrowthProjectionReproducibility() {
        let config = InterestConfiguration(
            principal: Money(rupees: 25_000),
            annualRatePercent: 9,
            years: 15,
            compoundingFrequency: .monthly
        )
        let first = interestCalculator.compare(configuration: config)
        let second = interestCalculator.compare(configuration: config)
        XCTAssertEqual(first, second)
    }
}

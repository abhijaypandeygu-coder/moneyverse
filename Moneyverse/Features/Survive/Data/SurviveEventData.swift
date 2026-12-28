import Foundation

/// Deterministic unexpected financial events for SURVIVE.
public enum SurviveEventData {
    public static let urgentDeviceOrMedicalRepair = FinancialEvent(
        eventID: "survive.urgent_repair",
        scenarioID: "survive.first_ten_thousand",
        title: "Unexpected ₹1,500 Urgent Expense",
        description: "Mid-month, your daily commute device breaks down and requires an immediate ₹1,500 repair to keep your routine running.",
        category: .deviceRepair,
        trigger: .explicitScenarioInstruction("survive_mid_month_shock"),
        resolutionOptions: [
            DecisionOption(
                optionID: "use_emergency_reserve",
                title: "Use Emergency Reserve (₹1,500)",
                description: "Withdraw ₹1,500 from your dedicated savings buffer.",
                effects: [.decreaseSavings(Money(rupees: 1_500))],
                consequenceDescription: "Emergency savings absorbed the ₹1,500 shock without disrupting your monthly cash or creating debt.",
                educationalLesson: "An emergency reserve exists specifically to absorb surprises without derailing your budget.",
                riskLevel: .low,
                isSoundFinancialChoice: true
            ),
            DecisionOption(
                optionID: "pay_from_cash",
                title: "Pay from Available Cash (₹1,500)",
                description: "Cover the ₹1,500 repair directly from remaining cash.",
                effects: [.recordExpense(Money(rupees: 1_500))],
                consequenceDescription: "Available cash decreased by ₹1,500, tightening your remaining monthly cushion.",
                educationalLesson: "Paying unexpected bills from cash avoids debt, though it reduces remaining liquidity.",
                riskLevel: .moderate,
                isSoundFinancialChoice: true
            ),
            DecisionOption(
                optionID: "borrow_short_term",
                title: "Borrow ₹1,500 Short-Term",
                description: "Cover the ₹1,500 repair using short-term credit when cash or savings are tight.",
                effects: [.increaseDebt(Money(rupees: 1_500))],
                consequenceDescription: "Debt increased by ₹1,500, reducing net worth and future financial flexibility.",
                educationalLesson: "Borrowing resolves immediate cash shortfalls at the cost of future repayment obligations.",
                riskLevel: .high,
                isSoundFinancialChoice: false
            )
        ],
        world: .survive,
        educationalLesson: "Preparing an emergency reserve prevents unexpected bills from turning into debt."
    )
}

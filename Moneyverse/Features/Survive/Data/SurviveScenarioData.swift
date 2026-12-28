import Foundation

/// Authoritative scenario definitions for World 01 — SURVIVE.
public enum SurviveScenarioData {
    public static let firstTenThousand = SurviveScenario(
        scenarioID: "survive.first_ten_thousand",
        title: "The First ₹10,000",
        narrative: ScenarioNarrative(
            headline: "One month. ₹10,000. Every choice has a cost.",
            paragraphs: [
                "You have ₹10,000 available for the coming month.",
                "You need to manage your everyday expenses, prepare for unexpected situations and make sure you do not run out of money before the month ends.",
                "You have several financial priorities, but your resources are limited. An unexpected expense could change everything."
            ],
            coreQuestion: "Can you make the right decisions?"
        ),
        objectives: [
            ScenarioObjective(id: "obj.budget", title: "Allocate your available budget"),
            ScenarioObjective(id: "obj.essentials", title: "Cover essential expenses"),
            ScenarioObjective(id: "obj.wants", title: "Identify unnecessary spending"),
            ScenarioObjective(id: "obj.emergency", title: "Prepare for an unexpected expense"),
            ScenarioObjective(id: "obj.finish", title: "Finish the scenario with a sustainable financial position")
        ],
        essentialDecisions: [
            housingDecision,
            foodDecision,
            transportAndUtilitiesDecision
        ],
        discretionaryDecision: discretionaryAccessoryDecision,
        emergencyEvent: SurviveEventData.urgentDeviceOrMedicalRepair,
        learningOutcomes: [
            "Prioritizing housing, food, and utilities protects baseline stability.",
            "Distinguishing needs from wants preserves cash and reveals opportunity costs.",
            "An emergency reserve prevents unexpected expenses from creating debt."
        ]
    )

    public static let housingDecision = FinancialDecision(
        decisionID: "survive.housing_choice",
        scenarioID: "survive.first_ten_thousand",
        world: .survive,
        category: .spending,
        title: "Housing & Utilities Commitment",
        scenarioDescription: "Your monthly rent and basic utilities (electricity and internet) are due.",
        characterOrEvent: "Fixed Monthly Obligation",
        options: [
            DecisionOption(
                optionID: "shared_housing",
                title: "Shared Room & Basic Utilities (₹3,500)",
                description: "Covers rent and essential utilities while keeping cash flexible.",
                effects: [.recordExpense(Money(rupees: 3_500))],
                consequenceDescription: "You paid ₹3,500 for essential housing and utilities, leaving room for food and emergencies.",
                educationalLesson: "Keeping fixed housing costs proportionate preserves flexibility for the rest of the month.",
                riskLevel: .low,
                isSoundFinancialChoice: true
            ),
            DecisionOption(
                optionID: "private_upgrade",
                title: "Private Studio Upgrade (₹5,000)",
                description: "More privacy and comfort, but consumes half of a ₹10,000 starting budget.",
                effects: [.recordExpense(Money(rupees: 5_000))],
                consequenceDescription: "You paid ₹5,000 for housing, significantly tightening your remaining monthly cash.",
                educationalLesson: "High fixed commitments reduce your margin of safety when surprises occur.",
                riskLevel: .moderate,
                isSoundFinancialChoice: false
            )
        ]
    )

    public static let foodDecision = FinancialDecision(
        decisionID: "survive.food_choice",
        scenarioID: "survive.first_ten_thousand",
        world: .survive,
        category: .spending,
        title: "Monthly Food & Groceries",
        scenarioDescription: "You need reliable, nutritious meals for the month without overspending.",
        characterOrEvent: "Daily Nutrition",
        options: [
            DecisionOption(
                optionID: "planned_groceries",
                title: "Planned Grocery Budget (₹2,000)",
                description: "Balanced home-cooked groceries with predictable weekly costs.",
                effects: [.recordExpense(Money(rupees: 2_000))],
                consequenceDescription: "You spent ₹2,000 on planned groceries, meeting nutrition needs efficiently.",
                educationalLesson: "Planning groceries ahead avoids impulse food spending while maintaining nutrition.",
                riskLevel: .low,
                isSoundFinancialChoice: true
            ),
            DecisionOption(
                optionID: "convenience_delivery",
                title: "Frequent Delivery & Convenience (₹3,200)",
                description: "Saves cooking time but adds ₹1,200 in delivery fees and markups.",
                effects: [.recordExpense(Money(rupees: 3_200))],
                consequenceDescription: "You spent ₹3,200 on food, reducing available cash by an extra ₹1,200.",
                educationalLesson: "Convenience markups quietly erode monthly cash flow.",
                riskLevel: .moderate,
                isSoundFinancialChoice: false
            )
        ]
    )

    public static let transportAndUtilitiesDecision = FinancialDecision(
        decisionID: "survive.transport_choice",
        scenarioID: "survive.first_ten_thousand",
        world: .survive,
        category: .spending,
        title: "Daily Commute & Connectivity",
        scenarioDescription: "Choose how you will commute and stay connected throughout the month.",
        characterOrEvent: "Mobility & Communication",
        options: [
            DecisionOption(
                optionID: "public_transit_pass",
                title: "Monthly Transit Pass & Mobile Plan (₹900)",
                description: "Predictable public transit pass and essential mobile data.",
                effects: [.recordExpense(Money(rupees: 900))],
                consequenceDescription: "You spent ₹900 on commuting and mobile essentials.",
                educationalLesson: "Fixed transit passes prevent per-trip cost creep.",
                riskLevel: .low,
                isSoundFinancialChoice: true
            ),
            DecisionOption(
                optionID: "on_demand_cabs",
                title: "Frequent On-Demand Cabs (₹2,000)",
                description: "Door-to-door convenience at more than double the cost.",
                effects: [.recordExpense(Money(rupees: 2_000))],
                consequenceDescription: "You spent ₹2,000 on transport, leaving ₹1,100 less for savings or emergencies.",
                educationalLesson: "Convenience transport can quickly consume discretionary and emergency buffers.",
                riskLevel: .moderate,
                isSoundFinancialChoice: false
            )
        ]
    )

    public static let discretionaryAccessoryDecision = FinancialDecision(
        decisionID: "survive.discretionary_accessory",
        scenarioID: "survive.first_ten_thousand",
        world: .survive,
        category: .spending,
        title: "Limited-Time Accessory Sale",
        scenarioDescription: "A ₹1,500 wireless accessory you have been eyeing is on sale today. Your current device still works fine.",
        characterOrEvent: "Needs vs Wants",
        options: [
            DecisionOption(
                optionID: "purchase_now",
                title: "Purchase Immediately (₹1,500)",
                description: "Buy the accessory now from your available cash.",
                effects: [.recordExpense(Money(rupees: 1_500))],
                consequenceDescription: "You spent ₹1,500 on a discretionary purchase. Your available cash decreased by ₹1,500, reducing flexibility for unexpected expenses.",
                educationalLesson: "Even affordable wants carry an opportunity cost against emergency readiness.",
                riskLevel: .moderate,
                isSoundFinancialChoice: false
            ),
            DecisionOption(
                optionID: "lower_cost_alternative",
                title: "Choose Essential Replacement Cable (₹500)",
                description: "Keep your existing device working at a third of the cost.",
                effects: [.recordExpense(Money(rupees: 500))],
                consequenceDescription: "You spent ₹500 instead of ₹1,500, preserving ₹1,000 in cash.",
                educationalLesson: "Lower-cost alternatives satisfy practical needs while protecting liquidity.",
                riskLevel: .low,
                isSoundFinancialChoice: true
            ),
            DecisionOption(
                optionID: "delay_purchase",
                title: "Delay Purchase Until Next Month (₹0)",
                description: "Wait until your emergency reserve is secure before upgrading.",
                effects: [.increaseCash(.zeroINR)],
                consequenceDescription: "You kept ₹1,500 in available cash, preserving full flexibility for unexpected events.",
                educationalLesson: "Delaying non-essential purchases strengthens your survival buffer.",
                riskLevel: .low,
                isSoundFinancialChoice: true
            )
        ]
    )
}

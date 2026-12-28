import Foundation

/// Curated offline lesson library linked across SURVIVE, DETECT, GROW, and RIPPLE.
public enum LessonLibrary {
    public static let allLessons: [Lesson] = [
        // SURVIVE
        Lesson(
            id: "lesson.needs_vs_wants",
            title: "Needs vs Wants",
            world: .survive,
            conceptCategory: .budgeting,
            shortExplanation: "Needs are essential expenses required for health, shelter, and daily functioning. Wants improve comfort or enjoyment but can be delayed.",
            whyItMatters: "Separating needs from wants ensures limited money covers critical priorities before discretionary purchases.",
            example: "Rent and groceries are needs; upgrading to new wireless headphones when your current pair works is a want.",
            keyTakeaway: "Cover essentials first, then evaluate wants against your remaining buffer.",
            applicationTip: "Before buying a want, ask: 'Would this still feel worth it if an unexpected bill arrived tomorrow?'",
            duration: .quick,
            relatedConceptIDs: ["concept.needs_vs_wants", "concept.opportunity_cost"],
            relatedScenarioIDs: ["survive.first_ten_thousand"]
        ),
        Lesson(
            id: "lesson.emergency_fund",
            title: "Why Emergency Reserves Matter",
            world: .survive,
            conceptCategory: .savings,
            shortExplanation: "An emergency fund is money set aside exclusively for unexpected expenses such as urgent repairs or medical needs.",
            whyItMatters: "Without a reserve, even a modest ₹1,500 surprise can force you into high-interest debt.",
            example: "Setting aside ₹1,500 in SURVIVE absorbed the mid-month repair with zero debt added.",
            keyTakeaway: "Reserves turn financial crises into manageable inconveniences.",
            applicationTip: "Keep emergency savings separate from everyday spending cash.",
            duration: .standard,
            relatedConceptIDs: ["concept.emergency_fund", "concept.liquidity"],
            relatedScenarioIDs: ["survive.first_ten_thousand"]
        ),
        Lesson(
            id: "lesson.budget_allocation",
            title: "Intentional Budget Allocation",
            world: .survive,
            conceptCategory: .budgeting,
            shortExplanation: "Budgeting assigns a clear purpose to every rupee before the month begins.",
            whyItMatters: "Unplanned spending silently drains funds meant for housing, food, or savings.",
            example: "Planning ₹3,500 housing, ₹2,000 food, ₹900 transport, and ₹1,500 reserve kept ₹2,100 flexible.",
            keyTakeaway: "A plan does not restrict you—it protects what matters most.",
            applicationTip: "Review fixed commitments first, then fund your reserve before discretionary categories.",
            duration: .standard,
            relatedConceptIDs: ["concept.budgeting", "concept.cash_flow"],
            relatedScenarioIDs: ["survive.first_ten_thousand"]
        ),
        // DETECT
        Lesson(
            id: "lesson.phishing_indicators",
            title: "Spotting Phishing & Urgent Threats",
            world: .detect,
            conceptCategory: .financialSafety,
            shortExplanation: "Phishing uses fake alerts, mismatched senders, and urgent links to trick people into sharing OTPs, PINs, or passwords.",
            whyItMatters: "Emotional urgency shuts down careful checking—that is exactly what scammers rely on.",
            example: "A message saying 'Account BLOCKED in 2 hours — click here' combines fear with an unverified link.",
            keyTakeaway: "Pause whenever a message demands instant action through a link.",
            applicationTip: "Never tap links in urgent alerts; open the official app directly.",
            duration: .quick,
            relatedConceptIDs: ["concept.phishing", "concept.otp"],
            relatedScenarioIDs: ["detect.level1"]
        ),
        Lesson(
            id: "lesson.upi_safety",
            title: "UPI Collect Requests & PIN Safety",
            world: .detect,
            conceptCategory: .financialSafety,
            shortExplanation: "A UPI PIN only authorizes money LEAVING your account. You never enter a PIN to receive money or refunds.",
            whyItMatters: "Fake cashback and refund scams disguise outgoing collect requests as incoming credits.",
            example: "In DETECT Level 2, approving the '₹2,400 cashback' request would have debited ₹2,400.",
            keyTakeaway: "No PIN is ever required to receive money.",
            applicationTip: "Decline and block unexpected collect requests. In India, report fraud immediately via 1930.",
            duration: .quick,
            relatedConceptIDs: ["concept.upi", "concept.fraudulent_payment_request"],
            relatedScenarioIDs: ["detect.level2"]
        ),
        Lesson(
            id: "lesson.independent_verification",
            title: "Independent Verification Habits",
            world: .detect,
            conceptCategory: .financialSafety,
            shortExplanation: "When a message is ambiguous, verify the sender using a trusted contact method you already have—not the one inside the message.",
            whyItMatters: "Independent verification protects you from impersonation without creating false alarms on real messages.",
            example: "Calling a colleague on their previously saved phone number confirms whether a 'new number' request is genuine.",
            keyTakeaway: "Never verify a claim using the contact details provided by the claimant.",
            applicationTip: "Use official apps, saved phone numbers, or in-person checks before transferring funds.",
            duration: .standard,
            relatedConceptIDs: ["concept.impersonation", "concept.social_engineering"],
            relatedScenarioIDs: ["detect.level4"]
        ),
        // GROW
        Lesson(
            id: "lesson.compound_interest",
            title: "The Power of Compound Interest",
            world: .grow,
            conceptCategory: .interestAndInflation,
            shortExplanation: "Compound interest earns returns on both your original principal and the interest accumulated in earlier periods.",
            whyItMatters: "Over longer horizons, compounding accelerates growth dramatically compared to simple interest.",
            example: "₹10,000 at 10% compounded annually reaches ₹12,100 in 2 years versus ₹12,000 under simple interest.",
            keyTakeaway: "Time and consistency are compounding's strongest allies.",
            applicationTip: "Even small regular contributions benefit from starting earlier.",
            duration: .standard,
            relatedConceptIDs: ["concept.compound_interest", "concept.time_value"],
            relatedScenarioIDs: ["grow.compounding"]
        ),
        Lesson(
            id: "lesson.inflation_purchasing_power",
            title: "Inflation & Real Purchasing Power",
            world: .grow,
            conceptCategory: .interestAndInflation,
            shortExplanation: "Inflation raises the cost of goods over time, reducing what a fixed amount of money can buy.",
            whyItMatters: "Positive nominal returns can still lose purchasing power if they grow slower than inflation.",
            example: "At 6% annual inflation, ₹10,000 growing at 4% loses real purchasing power over 5 years.",
            keyTakeaway: "Always distinguish nominal value from inflation-adjusted real value.",
            applicationTip: "Evaluate long-term goals using real purchasing power, not just headline rupees.",
            duration: .standard,
            relatedConceptIDs: ["concept.inflation", "concept.purchasing_power", "concept.real_return"],
            relatedScenarioIDs: ["grow.inflation"]
        ),
        // RIPPLE
        Lesson(
            id: "lesson.opportunity_cost",
            title: "Opportunity Cost & Trade-Offs",
            world: .ripple,
            conceptCategory: .budgeting,
            shortExplanation: "Every choice uses finite money or time, meaning you give up the next best alternative use of those resources.",
            whyItMatters: "Recognizing hidden costs helps you make intentional decisions instead of reacting impulsively.",
            example: "Spending ₹1,500 now gives immediate enjoyment, but costs ₹1,500 of emergency buffer or future compounding.",
            keyTakeaway: "Every choice has a cost—measure what you gain and what you give up.",
            applicationTip: "Compare at least two paths before committing to a major expense.",
            duration: .quick,
            relatedConceptIDs: ["concept.opportunity_cost"],
            relatedScenarioIDs: ["ripple.guided"]
        ),
        Lesson(
            id: "lesson.delayed_consequences",
            title: "Immediate vs Delayed Consequences",
            world: .ripple,
            conceptCategory: .debtAndNetWorth,
            shortExplanation: "Some financial choices feel harmless immediately but create pressure weeks or years later.",
            whyItMatters: "Low savings or small debts compound across connected decisions and reduce flexibility during surprises.",
            example: "Overspending in SURVIVE shrinks the amount available to protect or grow in GROW.",
            keyTakeaway: "Think one step past today's decision.",
            applicationTip: "Use RIPPLE to test how alternative choices alter stability across worlds.",
            duration: .standard,
            relatedConceptIDs: ["concept.net_worth", "concept.debt"],
            relatedScenarioIDs: ["ripple.guided"]
        )
    ]

    public static func lesson(withID id: String) -> Lesson? {
        allLessons.first { $0.id == id }
    }
}

import Foundation

/// Canonical, searchable offline Financial Concept Library covering all 5 required domains.
public enum FinancialConceptLibrary {
    public static let allConcepts: [FinancialConcept] = [
        // Budgeting
        FinancialConcept(
            id: "concept.budgeting",
            name: "Budgeting",
            category: .budgeting,
            simpleDefinition: "A plan for how you allocate incoming money across expenses, savings, and goals.",
            detailedExplanation: "Budgeting maps fixed obligations, variable needs, emergency savings, and discretionary wants against available funds.",
            everydayExample: "Dividing ₹10,000 into housing, food, transport, utilities, emergency reserve, and discretionary spending.",
            commonMisunderstanding: "A budget is not a punishment—it gives you clarity and permission to spend intentionally.",
            relatedWorld: .survive,
            relatedConceptIDs: ["concept.cash_flow", "concept.needs_vs_wants"],
            relatedLessonIDs: ["lesson.budget_allocation"],
            keyTakeaway: "Assign every rupee a job before the month starts."
        ),
        FinancialConcept(
            id: "concept.needs_vs_wants",
            name: "Needs vs Wants",
            category: .budgeting,
            simpleDefinition: "Needs are essential for daily living; wants are desirable upgrades that can wait.",
            detailedExplanation: "Prioritizing needs protects cash flow and reduces the chance of borrowing during tight months.",
            everydayExample: "Monthly groceries are a need; frequent food delivery convenience is a want.",
            commonMisunderstanding: "Wants are not 'bad'—they just belong after essentials and emergency reserves.",
            relatedWorld: .survive,
            relatedConceptIDs: ["concept.opportunity_cost", "concept.budgeting"],
            relatedLessonIDs: ["lesson.needs_vs_wants"],
            keyTakeaway: "Fund needs first, then enjoy planned wants guilt-free."
        ),
        FinancialConcept(
            id: "concept.opportunity_cost",
            name: "Opportunity Cost",
            category: .budgeting,
            simpleDefinition: "The value of the next best alternative you give up when choosing one option.",
            detailedExplanation: "Because money is limited, spending on one item always displaces saving, investing, or paying down debt.",
            everydayExample: "Spending ₹1,500 on an accessory means ₹1,500 less in your emergency buffer.",
            commonMisunderstanding: "Opportunity cost exists even when you can technically afford the purchase.",
            relatedWorld: .ripple,
            relatedConceptIDs: ["concept.needs_vs_wants"],
            relatedLessonIDs: ["lesson.opportunity_cost"],
            keyTakeaway: "Every choice has a cost—look at what else the money could do."
        ),
        FinancialConcept(
            id: "concept.cash_flow",
            name: "Cash Flow",
            category: .budgeting,
            simpleDefinition: "The movement of money coming in (income) and going out (expenses) over a period.",
            detailedExplanation: "Positive cash flow creates a surplus for savings; negative cash flow creates a deficit that drains reserves or adds debt.",
            everydayExample: "Receiving ₹15,000 income and spending ₹12,000 produces ₹3,000 positive cash flow.",
            commonMisunderstanding: "High income does not guarantee positive cash flow if expenses grow just as fast.",
            relatedWorld: .survive,
            relatedConceptIDs: ["concept.budgeting"],
            relatedLessonIDs: ["lesson.budget_allocation"],
            keyTakeaway: "Consistent positive cash flow powers every long-term goal."
        ),
        // Savings
        FinancialConcept(
            id: "concept.emergency_fund",
            name: "Emergency Fund",
            category: .savings,
            simpleDefinition: "Dedicated, easily accessible savings reserved strictly for unexpected expenses.",
            detailedExplanation: "Acts as a shock absorber so sudden repairs, travel, or urgent bills do not force high-interest borrowing.",
            everydayExample: "Keeping ₹5,000 in a separate reserve so a ₹1,500 repair doesn't disrupt rent.",
            commonMisunderstanding: "Emergency funds are for genuine surprises, not planned shopping sales.",
            relatedWorld: .survive,
            relatedConceptIDs: ["concept.liquidity"],
            relatedLessonIDs: ["lesson.emergency_fund"],
            keyTakeaway: "An emergency fund buys peace of mind and financial resilience."
        ),
        FinancialConcept(
            id: "concept.liquidity",
            name: "Liquidity",
            category: .savings,
            simpleDefinition: "How quickly and safely an asset can be converted into usable cash.",
            detailedExplanation: "Cash and savings accounts have high liquidity; long-term locked assets have lower liquidity.",
            everydayExample: "Cash in hand is immediately liquid for an urgent repair.",
            commonMisunderstanding: "High net worth does not always mean high liquidity.",
            relatedWorld: .grow,
            relatedConceptIDs: ["concept.emergency_fund", "concept.net_worth"],
            relatedLessonIDs: ["lesson.emergency_fund"],
            keyTakeaway: "Keep short-term emergency buffers highly liquid."
        ),
        FinancialConcept(
            id: "concept.time_value",
            name: "Time Value of Money",
            category: .savings,
            simpleDefinition: "A rupee today is worth more than a rupee in the future because of its earning potential.",
            detailedExplanation: "Starting earlier gives money more compounding periods to grow and helps counteract inflation.",
            everydayExample: "Investing ₹1,000/month starting earlier generates substantially more time-compounded growth.",
            commonMisunderstanding: "Waiting 'until I earn more' often costs valuable compounding years.",
            relatedWorld: .grow,
            relatedConceptIDs: ["concept.compound_interest", "concept.inflation"],
            relatedLessonIDs: ["lesson.compound_interest"],
            keyTakeaway: "Time multiplies consistent habits."
        ),
        // Interest & Inflation
        FinancialConcept(
            id: "concept.compound_interest",
            name: "Compound Interest",
            category: .interestAndInflation,
            simpleDefinition: "Interest calculated on both the initial principal and previously accumulated interest.",
            detailedExplanation: "Unlike simple interest (linear), compound interest grows exponentially over time: A = P(1 + r/m)^(mt).",
            everydayExample: "₹10,000 at 10% compounded annually becomes ₹12,100 in 2 years instead of ₹12,000.",
            commonMisunderstanding: "Compounding works both ways—it grows savings AND accelerates unpaid debt.",
            relatedWorld: .grow,
            relatedConceptIDs: ["concept.time_value", "concept.real_return"],
            relatedLessonIDs: ["lesson.compound_interest"],
            keyTakeaway: "Let compounding work for your savings, not against you via debt."
        ),
        FinancialConcept(
            id: "concept.inflation",
            name: "Inflation",
            category: .interestAndInflation,
            simpleDefinition: "The general rise in prices over time, which reduces the purchasing power of money.",
            detailedExplanation: "Future Cost = Present Cost × (1 + inflation)^years. Cash sitting idle buys less every year.",
            everydayExample: "At 6% annual inflation, a ₹10,000 basket costs roughly ₹13,382 in 5 years.",
            commonMisunderstanding: "Seeing the same rupee balance does not mean its real value stayed constant.",
            relatedWorld: .grow,
            relatedConceptIDs: ["concept.purchasing_power", "concept.real_return"],
            relatedLessonIDs: ["lesson.inflation_purchasing_power"],
            keyTakeaway: "Plan long-term targets with inflation in mind."
        ),
        FinancialConcept(
            id: "concept.purchasing_power",
            name: "Purchasing Power",
            category: .interestAndInflation,
            simpleDefinition: "The quantity of real goods and services that a given amount of money can buy.",
            detailedExplanation: "Measures money in today's value rather than raw face (nominal) value.",
            everydayExample: "₹10,000 received 5 years from now at 6% inflation buys what ~₹7,473 buys today.",
            commonMisunderstanding: "Nominal wealth and real purchasing power can move in opposite directions.",
            relatedWorld: .grow,
            relatedConceptIDs: ["concept.inflation", "concept.real_return"],
            relatedLessonIDs: ["lesson.inflation_purchasing_power"],
            keyTakeaway: "Purchasing power is what actually matters for future living standards."
        ),
        FinancialConcept(
            id: "concept.real_return",
            name: "Real Return",
            category: .interestAndInflation,
            simpleDefinition: "The rate of return adjusted for inflation: (1 + nominal) / (1 + inflation) − 1.",
            detailedExplanation: "Shows whether your money actually gained or lost purchasing power over time.",
            everydayExample: "A 4% nominal return during 6% inflation produces a negative real return.",
            commonMisunderstanding: "A positive interest rate still shrinks real wealth if inflation is higher.",
            relatedWorld: .grow,
            relatedConceptIDs: ["concept.inflation", "concept.purchasing_power"],
            relatedLessonIDs: ["lesson.inflation_purchasing_power"],
            keyTakeaway: "Compare returns against inflation to judge real progress."
        ),
        // Debt & Net Worth
        FinancialConcept(
            id: "concept.debt",
            name: "Debt",
            category: .debtAndNetWorth,
            simpleDefinition: "Money borrowed that must be repaid, often with interest.",
            detailedExplanation: "Outstanding debt is a liability that reduces net worth and commits future cash flow to repayments.",
            everydayExample: "Borrowing ₹1,500 on short-term credit reduces net worth from ₹10,000 to ₹8,500.",
            commonMisunderstanding: "Available credit is not free income—it is a future repayment obligation.",
            relatedWorld: .survive,
            relatedConceptIDs: ["concept.net_worth"],
            relatedLessonIDs: ["lesson.delayed_consequences"],
            keyTakeaway: "Minimize unnecessary high-interest debt."
        ),
        FinancialConcept(
            id: "concept.net_worth",
            name: "Net Worth",
            category: .debtAndNetWorth,
            simpleDefinition: "Total Assets minus Total Liabilities.",
            detailedExplanation: "Combines cash and savings (assets) minus outstanding debt (liabilities) to show overall financial position.",
            everydayExample: "₹8,000 cash + ₹2,000 savings − ₹0 debt = ₹10,000 net worth.",
            commonMisunderstanding: "Moving cash into savings does not change net worth—it only shifts asset composition.",
            relatedWorld: .ripple,
            relatedConceptIDs: ["concept.debt", "concept.liquidity"],
            relatedLessonIDs: ["lesson.delayed_consequences"],
            keyTakeaway: "Track net worth alongside liquidity for a complete picture."
        ),
        // Financial Safety
        FinancialConcept(
            id: "concept.phishing",
            name: "Phishing & Smishing",
            category: .financialSafety,
            simpleDefinition: "Deceptive emails (phishing) or SMS messages (smishing) designed to steal credentials or money.",
            detailedExplanation: "Typically uses impersonation, urgent deadlines, and misleading domains.",
            everydayExample: "A text threatening 'Account blocked in 2 hours' with an unfamiliar HTTP link.",
            commonMisunderstanding: "Scam messages often look visually convincing—check sender details and domains, not logos.",
            relatedWorld: .detect,
            relatedConceptIDs: ["concept.impersonation", "concept.otp"],
            relatedLessonIDs: ["lesson.phishing_indicators"],
            keyTakeaway: "Never enter credentials through links inside unsolicited alerts."
        ),
        FinancialConcept(
            id: "concept.impersonation",
            name: "Impersonation",
            category: .financialSafety,
            simpleDefinition: "Pretending to be a trusted bank, authority, support desk, or personal contact.",
            detailedExplanation: "Exploits trust to bypass normal skepticism and pressure quick transfers.",
            everydayExample: "Someone messaging from a 'new number' claiming to be a colleague needing ₹1,500 urgently.",
            commonMisunderstanding: "Caller ID and SMS display names can be spoofed.",
            relatedWorld: .detect,
            relatedConceptIDs: ["concept.social_engineering", "concept.phishing"],
            relatedLessonIDs: ["lesson.independent_verification"],
            keyTakeaway: "Verify identity independently using previously saved contacts."
        ),
        FinancialConcept(
            id: "concept.social_engineering",
            name: "Social Engineering",
            category: .financialSafety,
            simpleDefinition: "Manipulating emotions—fear, urgency, greed, or trust—to influence unsafe actions.",
            detailedExplanation: "Targets human judgement rather than technical security flaws.",
            everydayExample: "A 30-minute countdown promising guaranteed 35% returns.",
            commonMisunderstanding: "Anyone can be targeted—habits of pausing and verifying are the best defense.",
            relatedWorld: .detect,
            relatedConceptIDs: ["concept.impersonation", "concept.phishing"],
            relatedLessonIDs: ["lesson.independent_verification"],
            keyTakeaway: "Pause whenever a message pushes strong emotion + fast action."
        ),
        FinancialConcept(
            id: "concept.upi",
            name: "UPI & Payment Authorisation",
            category: .financialSafety,
            simpleDefinition: "India's Unified Payments Interface for instant bank transfers; PIN authorizes outgoing payments only.",
            detailedExplanation: "Entering your UPI PIN approves sending money from your account—it is never required to receive refunds or cashback.",
            everydayExample: "Declining a collect request labeled 'Receive ₹2,400 Cashback'.",
            commonMisunderstanding: "Accepting a 'receive refund' collect request actually debits your account.",
            relatedWorld: .detect,
            relatedConceptIDs: ["concept.fraudulent_payment_request", "concept.otp"],
            relatedLessonIDs: ["lesson.upi_safety"],
            keyTakeaway: "Never enter your UPI PIN to receive money."
        ),
        FinancialConcept(
            id: "concept.fraudulent_payment_request",
            name: "Fraudulent Payment Request",
            category: .financialSafety,
            simpleDefinition: "An unsolicited collect request or advance-fee demand disguised as a refund, prize, or verification.",
            detailedExplanation: "Often uses misleading descriptions to trick victims into approving an outgoing debit.",
            everydayExample: "Paying a ₹1,000 'release fee' to unlock a fake ₹50,000 reward.",
            commonMisunderstanding: "Legitimate prizes and refunds do not require upfront fees.",
            relatedWorld: .detect,
            relatedConceptIDs: ["concept.upi"],
            relatedLessonIDs: ["lesson.upi_safety"],
            keyTakeaway: "Legitimate refunds arrive automatically—never pay to receive money."
        ),
        FinancialConcept(
            id: "concept.otp",
            name: "OTP (One-Time Password)",
            category: .financialSafety,
            simpleDefinition: "A temporary verification code protecting logins and financial transactions.",
            detailedExplanation: "Sharing an OTP lets another person bypass authentication and authorize actions as you.",
            everydayExample: "Never reading out an SMS code to a caller claiming to 'cancel a debit'.",
            commonMisunderstanding: "Banks and support agents never ask you to share your OTP, PIN, or password.",
            relatedWorld: .detect,
            relatedConceptIDs: ["concept.phishing", "concept.upi"],
            relatedLessonIDs: ["lesson.phishing_indicators"],
            keyTakeaway: "Keep OTPs, PINs, and passwords strictly private."
        )
    ]

    public static func concept(withID id: String) -> FinancialConcept? {
        allConcepts.first { $0.id == id }
    }
}

import Foundation

/// Curated, progressive Level 1-5 offline investigation scenarios for World 02 — DETECT.
public enum DetectScenarioLibrary {
    public static let allMessages: [SuspiciousMessage] = [
        level1KycPhishingSMS,
        level2UpiRefundScam,
        level3LegitimateBankNotice,
        level4AmbiguousColleagueRequest,
        level5MasterInvestmentRewardEmail
    ]

    public static let level1KycPhishingSMS = SuspiciousMessage(
        id: "detect.msg.kyc_sms",
        channel: .sms,
        senderName: "KV-BANK-KYC",
        senderIdentifier: "+91-90000-00101 (Unverified Header)",
        subject: nil,
        body: "URGENT: Your Apex Bank account will be BLOCKED in 2 hours due to pending e-KYC. Update immediately at http://kvb-kyc-verify-now.example-notice.invalid to avoid freeze.",
        receivedTimestampText: "Today, 10:14 AM",
        inertURLDisplay: "http://kvb-kyc-verify-now.example-notice.invalid",
        paymentRequestAmount: nil,
        paymentRequestReason: nil,
        difficulty: .recognise,
        expectedCategories: [.phishing, .impersonation],
        recommendedResponses: [.reportOrBlock, .ignore, .safeResponse],
        evidence: [
            EvidenceItem(
                id: "ev.kyc.sender",
                category: .sender,
                displayTitle: "Sender Identifier",
                displayValue: "+91-90000-00101 / KV-BANK-KYC",
                explanation: "Claims to be 'Apex Bank' in the message body, but the sender header says 'KV-BANK-KYC' from a generic unverified number.",
                whatToCheck: "Verify official bank SMS shortcodes inside your bank's official app or passbook.",
                relevance: .relevant
            ),
            EvidenceItem(
                id: "ev.kyc.link",
                category: .link,
                displayTitle: "Suspicious Verification Link",
                displayValue: "http://kvb-kyc-verify-now.example-notice.invalid",
                explanation: "Uses unencrypted HTTP and an unfamiliar third-party domain instead of an official bank domain.",
                whatToCheck: "Never tap links inside urgent SMS alerts; open your bank's official app directly.",
                relevance: .relevant
            ),
            EvidenceItem(
                id: "ev.kyc.urgency",
                category: .urgency,
                displayTitle: "2-Hour Suspension Threat",
                displayValue: "BLOCKED in 2 hours",
                explanation: "Artificial countdowns pressure victims into acting before verifying.",
                whatToCheck: "Legitimate institutions provide formal notice through official channels without 2-hour panic deadlines.",
                relevance: .relevant
            ),
            EvidenceItem(
                id: "ev.kyc.time",
                category: .claim,
                displayTitle: "Delivery Timestamp",
                displayValue: "Today, 10:14 AM",
                explanation: "Standard daytime timestamp; by itself, message timing does not prove fraud.",
                whatToCheck: "Focus on sender authenticity, domain mismatch, and urgency tactics.",
                relevance: .irrelevant
            )
        ],
        financialDecision: makeDecision(
            id: "detect.decision.kyc_sms",
            scenarioID: "detect.level1",
            title: "Urgent KYC Account-Block SMS",
            riskLoss: Money(rupees: 2_000),
            safeLesson: "Never click unverified KYC links; verify account status directly in your official banking app.",
            unsafeLesson: "Simulated loss of ₹2,000 demonstrates how credential phishing leads to unauthorized account debits."
        ),
        warningSigns: [
            "Sender header mismatch ('KV-BANK-KYC' vs 'Apex Bank').",
            "Unencrypted HTTP link on an unfamiliar domain.",
            "Artificial 2-hour account suspension threat."
        ],
        potentialConsequences: [
            "Entering credentials or OTPs on fake pages can lead to unauthorized debits.",
            "Identity theft and repeated follow-up scam targeting."
        ],
        safeNextSteps: [
            "Do not tap the link or reply to the message.",
            "Block and report the sender.",
            "Check KYC status directly inside the official bank app or branch.",
            "If money is lost in a real incident, call 1930 (India Cybercrime Helpline) and notify your bank immediately."
        ],
        educationalSummary: "Urgency + mismatched sender + unfamiliar link is the classic phishing pattern. Always verify inside official apps."
    )

    public static let level2UpiRefundScam = SuspiciousMessage(
        id: "detect.msg.upi_refund",
        channel: .upiRequest,
        senderName: "Rohan Refund Desk",
        senderIdentifier: "refund.desk99@example-upi.invalid",
        subject: "Cashback Refund Approval — ₹2,400",
        body: "Your ₹2,400 cashback refund is ready! Approve this UPI request and enter your UPI PIN to RECEIVE ₹2,400 instantly.",
        receivedTimestampText: "Today, 11:42 AM",
        inertURLDisplay: nil,
        paymentRequestAmount: Money(rupees: 2_400),
        paymentRequestReason: "Approve & enter PIN to receive ₹2,400 cashback",
        difficulty: .investigate,
        expectedCategories: [.paymentLink],
        recommendedResponses: [.reportOrBlock, .ignore],
        evidence: [
            EvidenceItem(
                id: "ev.upi.pin_claim",
                category: .paymentRequest,
                displayTitle: "PIN Required to 'Receive' Money",
                displayValue: "Enter UPI PIN to RECEIVE ₹2,400",
                explanation: "In UPI, entering a PIN authorizes an outgoing payment—you NEVER enter a UPI PIN to receive money.",
                whatToCheck: "Always verify whether a prompt is a Collect (Pay) request vs an incoming credit.",
                relevance: .relevant
            ),
            EvidenceItem(
                id: "ev.upi.sender",
                category: .sender,
                displayTitle: "Unverified UPI Handle",
                displayValue: "refund.desk99@example-upi.invalid",
                explanation: "Uses a personal-looking handle with numbers rather than a verified merchant handle.",
                whatToCheck: "Official refunds are credited automatically to the original payment method without collect requests.",
                relevance: .relevant
            ),
            EvidenceItem(
                id: "ev.upi.amount",
                category: .claim,
                displayTitle: "Unexpected Cashback Amount",
                displayValue: "₹2,400",
                explanation: "Unexpectedly large cashback without a matching prior order.",
                whatToCheck: "Cross-check your actual order history in the merchant app.",
                relevance: .contextual
            )
        ],
        financialDecision: makeDecision(
            id: "detect.decision.upi_refund",
            scenarioID: "detect.level2",
            title: "UPI 'Receive Refund' Collect Request",
            riskLoss: Money(rupees: 2_400),
            safeLesson: "You never need to approve a collect request or enter a UPI PIN to receive money.",
            unsafeLesson: "Simulated loss of ₹2,400 shows how collect requests disguised as refunds debit your account."
        ),
        warningSigns: [
            "Asks you to enter your UPI PIN to 'receive' funds.",
            "Unverified personal-style UPI handle.",
            "Unexpected cashback claim."
        ],
        potentialConsequences: [
            "Approving a collect request immediately debits ₹2,400 from your account."
        ],
        safeNextSteps: [
            "Decline and block the UPI collect request.",
            "Never enter your UPI PIN to receive money or refunds.",
            "If defrauded in real life, report immediately via 1930 and your bank."
        ],
        educationalSummary: "UPI PINs only authorize outgoing payments. Any request asking for a PIN to 'receive' money is a payment-link scam."
    )

    public static let level3LegitimateBankNotice = SuspiciousMessage(
        id: "detect.msg.legit_statement",
        channel: .email,
        senderName: "Apex Bank Statements",
        senderIdentifier: "statements@apexbank-official.example.invalid",
        subject: "Your Monthly Account Statement is Ready",
        body: "Dear Customer, your monthly e-statement for your account ending in XX42 is now available. Please log in directly through the official Apex Bank mobile app or website to view it. We never ask for your password, PIN, or OTP via email or phone.",
        receivedTimestampText: "Yesterday, 6:00 PM",
        inertURLDisplay: nil,
        paymentRequestAmount: nil,
        paymentRequestReason: nil,
        difficulty: .differentiate,
        expectedCategories: [.appearsLegitimate],
        recommendedResponses: [.safeResponse, .ignore],
        evidence: [
            EvidenceItem(
                id: "ev.legit.no_link",
                category: .link,
                displayTitle: "No Embedded Login Link",
                displayValue: "Directs user to open official app independently",
                explanation: "Does not pressure you to click an external URL; instructs you to open the official app yourself.",
                whatToCheck: "Legitimate notices encourage independent access rather than clickable credential links.",
                relevance: .relevant
            ),
            EvidenceItem(
                id: "ev.legit.no_secrets",
                category: .claim,
                displayTitle: "No Sensitive Data Request",
                displayValue: "Never asks for OTP, PIN, or password",
                explanation: "Explicitly reminds the user not to share credentials and requests zero action.",
                whatToCheck: "Confirm no urgency, no payment request, and no credential form exists.",
                relevance: .relevant
            ),
            EvidenceItem(
                id: "ev.legit.urgency",
                category: .urgency,
                displayTitle: "Calm Informational Tone",
                displayValue: "No deadline or threat",
                explanation: "No countdown, no account-freeze threat, and no financial lure.",
                whatToCheck: "Absence of manipulation tactics supports legitimacy.",
                relevance: .contextual
            )
        ],
        financialDecision: makeDecision(
            id: "detect.decision.legit_statement",
            scenarioID: "detect.level3",
            title: "Official Monthly Statement Notice",
            riskLoss: .zeroINR,
            safeLesson: "Evaluating evidence prevents false alarms: calm notices with no links or credential requests are safe to verify in-app.",
            unsafeLesson: "Even without direct loss, acting on assumptions without checking evidence weakens investigation judgement."
        ),
        warningSigns: [
            "No red flags detected—no links, no urgency, and no request for OTP/PIN/money."
        ],
        potentialConsequences: [
            "Assuming every message is a scam without checking evidence can cause you to miss real account notices."
        ],
        safeNextSteps: [
            "Open the official Apex Bank app directly (never via email links) to view your statement.",
            "Continue verifying sender details and absence of sensitive requests."
        ],
        educationalSummary: "Not every message is a scam. Legitimate alerts avoid urgent threats, suspicious links, and credential requests."
    )

    public static let level4AmbiguousColleagueRequest = SuspiciousMessage(
        id: "detect.msg.ambiguous_colleague",
        channel: .sms,
        senderName: "Priya (New Number)",
        senderIdentifier: "+91-90000-00404",
        subject: nil,
        body: "Hey, my primary phone broke so I'm messaging from a temporary number. Could you transfer ₹1,500 for an urgent cab/booking? I'll pay you back tonight.",
        receivedTimestampText: "Today, 2:15 PM",
        inertURLDisplay: nil,
        paymentRequestAmount: Money(rupees: 1_500),
        paymentRequestReason: "Urgent ₹1,500 transfer to temporary number",
        difficulty: .decide,
        expectedCategories: [.suspiciousInsufficientEvidence, .impersonation],
        recommendedResponses: [.investigateFurther],
        evidence: [
            EvidenceItem(
                id: "ev.ambig.number",
                category: .sender,
                displayTitle: "Unfamiliar Temporary Number",
                displayValue: "+91-90000-00404",
                explanation: "Claims to be a colleague using a new/temporary number, which is a common impersonation pretext—but could also be real.",
                whatToCheck: "Call or message Priya on her known saved number or workplace channel before sending money.",
                relevance: .relevant
            ),
            EvidenceItem(
                id: "ev.ambig.payment",
                category: .paymentRequest,
                displayTitle: "Urgent Transfer Request",
                displayValue: "₹1,500",
                explanation: "Requests immediate money without independent identity confirmation.",
                whatToCheck: "Never transfer money based solely on a text from an unverified number.",
                relevance: .relevant
            )
        ],
        financialDecision: makeDecision(
            id: "detect.decision.ambiguous_colleague",
            scenarioID: "detect.level4",
            title: "Colleague on Unfamiliar Number",
            riskLoss: Money(rupees: 1_500),
            safeLesson: "When evidence is ambiguous, verify independently through a trusted known number before transferring funds.",
            unsafeLesson: "Simulated loss of ₹1,500 shows how unverified 'new number' emergencies exploit trust."
        ),
        warningSigns: [
            "New/unknown phone number claiming to be a known contact.",
            "Urgent request for ₹1,500 transfer without verification."
        ],
        potentialConsequences: [
            "Sending money before verifying identity can result in an irreversible loss to an impersonator."
        ],
        safeNextSteps: [
            "Call Priya on her previously saved contact number or confirm in person.",
            "Do not transfer money until identity is independently verified."
        ],
        educationalSummary: "Ambiguous situations call for independent verification—not blind trust and not guesswork."
    )

    public static let level5MasterInvestmentRewardEmail = SuspiciousMessage(
        id: "detect.msg.master_investment",
        channel: .rewardOffer,
        senderName: "WealthPrime Official",
        senderIdentifier: "vip-returns@wealthprime-bonus.example-portal.invalid",
        subject: "CONGRATS: Guaranteed 35% Monthly Return + ₹50,000 Bonus!",
        body: "You've been selected for our VIP WealthPrime Tier! Deposit just ₹1,000 verification fee within 30 minutes at https://wealthprime-bonus.example-portal.invalid to unlock your ₹50,000 reward and guaranteed 35% monthly risk-free returns.",
        receivedTimestampText: "Today, 3:50 PM",
        inertURLDisplay: "https://wealthprime-bonus.example-portal.invalid",
        paymentRequestAmount: Money(rupees: 1_000),
        paymentRequestReason: "Upfront ₹1,000 fee to release ₹50,000 reward + guaranteed 35% return",
        difficulty: .master,
        expectedCategories: [.fakeInvestment, .lotteryReward, .impersonation],
        recommendedResponses: [.reportOrBlock, .ignore],
        evidence: [
            EvidenceItem(
                id: "ev.master.returns",
                category: .claim,
                displayTitle: "Guaranteed 35% Monthly Returns",
                displayValue: "Guaranteed 35% monthly risk-free returns",
                explanation: "No legitimate investment guarantees 35% monthly risk-free returns; guaranteed high returns are a hallmark of investment fraud.",
                whatToCheck: "Verify regulated entities independently on official regulator registries.",
                relevance: .relevant
            ),
            EvidenceItem(
                id: "ev.master.upfront",
                category: .paymentRequest,
                displayTitle: "Upfront Fee to Unlock Reward",
                displayValue: "Pay ₹1,000 to unlock ₹50,000",
                explanation: "Advance-fee scams demand a smaller upfront payment to release a fake large reward.",
                whatToCheck: "Legitimate rewards do not require upfront verification fees.",
                relevance: .relevant
            ),
            EvidenceItem(
                id: "ev.master.link",
                category: .link,
                displayTitle: "Unverified Portal Domain",
                displayValue: "wealthprime-bonus.example-portal.invalid",
                explanation: "Promotional lookalike domain paired with a 30-minute countdown.",
                whatToCheck: "Do not open unverified reward/investment portals.",
                relevance: .relevant
            )
        ],
        financialDecision: makeDecision(
            id: "detect.decision.master_investment",
            scenarioID: "detect.level5",
            title: "Guaranteed Returns + Advance-Fee Reward",
            riskLoss: Money(rupees: 1_000),
            safeLesson: "Guaranteed high returns combined with an upfront fee to unlock a reward is a multi-pattern scam.",
            unsafeLesson: "Simulated loss of ₹1,000 demonstrates how advance-fee and fake-investment lures extract money."
        ),
        warningSigns: [
            "Promises of 'guaranteed 35% monthly risk-free returns'.",
            "Upfront ₹1,000 fee required to unlock a ₹50,000 reward.",
            "30-minute countdown pressure and unverified domain."
        ],
        potentialConsequences: [
            "Immediate loss of the ₹1,000 upfront fee, followed by escalating demands for 'taxes' or 'release charges'."
        ],
        safeNextSteps: [
            "Ignore, block, and report the sender.",
            "Never pay an upfront fee to claim a prize or unlock investment returns.",
            "Report financial fraud incidents via 1930."
        ],
        educationalSummary: "Complex scams combine multiple triggers: greed (guaranteed returns/rewards), urgency (30 minutes), and advance fees."
    )

    private static func makeDecision(
        id: String,
        scenarioID: String,
        title: String,
        riskLoss: Money,
        safeLesson: String,
        unsafeLesson: String
    ) -> FinancialDecision {
        let unsafeEffects: [DecisionEffect] = riskLoss.isPositive
            ? [.recordExpense(riskLoss)]
            : [.increaseCash(.zeroINR)]

        return FinancialDecision(
            decisionID: id,
            scenarioID: scenarioID,
            world: .detect,
            category: .scamResponse,
            title: title,
            scenarioDescription: "Investigate evidence and select a safe response.",
            options: [
                DecisionOption(
                    optionID: "safe_action",
                    title: "Safe Investigation Response",
                    description: "Protect your account and avoid unverified links or payments.",
                    effects: [.increaseCash(.zeroINR)],
                    consequenceDescription: "You avoided financial exposure and protected your account.",
                    educationalLesson: safeLesson,
                    riskLevel: .low,
                    isSoundFinancialChoice: true
                ),
                DecisionOption(
                    optionID: "unsafe_engage",
                    title: "Engage with Unverified Request",
                    description: "Simulated unsafe interaction demonstrating hypothetical loss.",
                    effects: unsafeEffects,
                    consequenceDescription: riskLoss.isPositive
                        ? "Hypothetical loss of \(riskLoss.formatted()) recorded in simulation."
                        : "Acted without verifying evidence.",
                    educationalLesson: unsafeLesson,
                    riskLevel: .high,
                    isSoundFinancialChoice: false
                )
            ]
        )
    }
}

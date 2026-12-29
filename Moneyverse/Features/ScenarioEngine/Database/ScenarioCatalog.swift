import Foundation

/// Offline, data-driven catalog of fictional characters and branching MONEYVERSE scenarios.
public enum ScenarioCatalog {
    public static let characters: [CharacterProfile] = [
        CharacterProfile(
            id: "char.narrator",
            displayName: "MONEYVERSE Narrator",
            role: .narrator,
            description: "Guides you through key choices and consequences.",
            systemImage: "sparkles",
            communicationStyle: "Calm, clear, and objective."
        ),
        CharacterProfile(
            id: "char.maya",
            displayName: "Maya",
            role: .friend,
            description: "A college friend who enjoys weekend plans and spontaneous sales.",
            systemImage: "person.crop.circle.fill",
            communicationStyle: "Warm, upbeat, and casual."
        ),
        CharacterProfile(
            id: "char.kabir",
            displayName: "Kabir",
            role: .mentor,
            description: "A practical financial guide focused on resilience and long-term habits.",
            systemImage: "person.badge.shield.checkmark.fill",
            communicationStyle: "Supportive, thoughtful, and analytical."
        ),
        CharacterProfile(
            id: "char.unknown",
            displayName: "Unverified Sender",
            role: .suspiciousSender,
            description: "Sends urgent promotional or account-verification messages.",
            systemImage: "exclamationmark.bubble.fill",
            communicationStyle: "Urgent, pressuring, and vague."
        )
    ]

    public static func character(withID id: String?) -> CharacterProfile? {
        guard let id else { return nil }
        return characters.first { $0.id == id }
    }

    public static let scenarios: [NarrativeScenario] = [
        firstTenThousandStory,
        urgentRewardStory,
        compoundingCrossroadsStory
    ]

    // MARK: - Scenario 1: SURVIVE (Beginner)

    public static let firstTenThousandStory = NarrativeScenario(
        id: "story.first_ten_thousand",
        title: "The First ₹10,000",
        summary: "Manage your monthly cash, face a tempting sale, and handle a surprise expense.",
        world: .survive,
        category: .budgeting,
        difficulty: .beginner,
        version: 1,
        metadata: NarrativeScenarioMetadata(
            estimatedMinutes: 3,
            learningObjectives: [
                "Separate essential priorities from discretionary temptations.",
                "See how early savings change later emergency options."
            ],
            conceptIDs: ["concept.needs_vs_wants", "concept.emergency_fund"],
            prerequisiteScenarioIDs: [],
            tags: ["Budget", "Reserve", "Trade-Off"]
        ),
        characterIDs: ["char.narrator", "char.maya", "char.kabir"],
        entryEventID: "ev.10k.intro",
        events: [
            NarrativeEvent(
                id: "ev.10k.intro",
                type: .introduction,
                title: "Start of the Month",
                bodyTemplate: "You currently have {remainingCash} available cash and {savingsBalance} in savings. Maya invites you to check out a limited-time weekend sale.",
                characterID: "char.narrator",
                nextEventID: "ev.10k.maya_invite"
            ),
            NarrativeEvent(
                id: "ev.10k.maya_invite",
                type: .decision,
                title: "Maya's Weekend Invitation",
                bodyTemplate: "\"The wireless earbuds are ₹1,500 off today! Want to grab them now, or set that money aside?\"",
                characterID: "char.maya",
                choices: [
                    NarrativeChoice(
                        id: "choice.10k.save",
                        title: "Set ₹1,500 Aside in Savings",
                        description: "Transfer ₹1,500 into your emergency reserve.",
                        destinationEventID: "ev.10k.shock_prepared",
                        setsFlag: "saved_early",
                        conditions: [.minimumCash(Money(rupees: 1_500))],
                        financialEffects: [.transferCashToSavings(Money(rupees: 1_500))],
                        outcomeTemplate: "You transferred ₹1,500 to savings. Available cash is now {remainingCash} and savings are {savingsBalance}.",
                        learningTakeaway: "Reserving money early builds a cushion before surprises appear."
                    ),
                    NarrativeChoice(
                        id: "choice.10k.spend",
                        title: "Buy the ₹1,500 Deal Now",
                        description: "Spend ₹1,500 from available cash.",
                        destinationEventID: "ev.10k.shock_tight",
                        setsFlag: "spent_early",
                        conditions: [.minimumCash(Money(rupees: 1_500))],
                        financialEffects: [.recordExpense(Money(rupees: 1_500))],
                        outcomeTemplate: "You spent ₹1,500 on the sale. Available cash is now {remainingCash}.",
                        learningTakeaway: "Every discretionary choice carries an opportunity cost."
                    )
                ]
            ),
            NarrativeEvent(
                id: "ev.10k.shock_prepared",
                type: .consequence,
                title: "Prepared for the Unexpected",
                bodyTemplate: "Two weeks later, Kabir notices your buffer: \"Because you kept {savingsBalance} in savings, a surprise repair won't derail your month.\"",
                characterID: "char.kabir",
                nextEventID: "ev.10k.complete"
            ),
            NarrativeEvent(
                id: "ev.10k.shock_tight",
                type: .consequence,
                title: "Tighter Margin",
                bodyTemplate: "Kabir reflects: \"With {remainingCash} left and {savingsBalance} in savings, unexpected costs now leave less room to maneuver.\"",
                characterID: "char.kabir",
                nextEventID: "ev.10k.complete"
            ),
            NarrativeEvent(
                id: "ev.10k.complete",
                type: .completion,
                title: "Chapter Complete",
                bodyTemplate: "Your story concludes with {remainingCash} cash, {savingsBalance} savings, and a stability score of {currentScore}/100.",
                characterID: "char.narrator",
                isTerminal: true
            )
        ]
    )

    // MARK: - Scenario 2: DETECT (Intermediate)

    public static let urgentRewardStory = NarrativeScenario(
        id: "story.urgent_reward",
        title: "The Urgent Reward Text",
        summary: "An unverified sender claims you won a ₹5,000 bonus requiring instant action.",
        world: .detect,
        category: .phishingAndScams,
        difficulty: .intermediate,
        version: 1,
        metadata: NarrativeScenarioMetadata(
            estimatedMinutes: 3,
            learningObjectives: [
                "Pause and resist countdown urgency.",
                "Verify claims independently instead of clicking message links."
            ],
            conceptIDs: ["concept.phishing", "concept.impersonation"],
            prerequisiteScenarioIDs: [],
            tags: ["Phishing", "Verification", "Safety"]
        ),
        characterIDs: ["char.narrator", "char.unknown", "char.kabir"],
        entryEventID: "ev.reward.intro",
        events: [
            NarrativeEvent(
                id: "ev.reward.intro",
                type: .decision,
                title: "Suspicious Message Arrives",
                bodyTemplate: "\"CONGRATS! Claim your ₹5,000 bonus in 10 minutes by paying a ₹500 verification fee.\" How do you respond?",
                characterID: "char.unknown",
                choices: [
                    NarrativeChoice(
                        id: "choice.reward.verify",
                        title: "Verify Independently & Block",
                        description: "Do not pay; check official channels and block the sender.",
                        destinationEventID: "ev.reward.safe",
                        setsFlag: "verified_sender",
                        financialEffects: [],
                        outcomeTemplate: "Smart pause! You kept {remainingCash} untouched and avoided an advance-fee scam.",
                        learningTakeaway: "Legitimate rewards never charge upfront verification fees."
                    ),
                    NarrativeChoice(
                        id: "choice.reward.pay",
                        title: "Pay ₹500 Fee (Simulated Risk)",
                        description: "Test the hypothetical consequence of trusting the sender.",
                        destinationEventID: "ev.reward.risk",
                        setsFlag: "fell_for_fee",
                        conditions: [.minimumCash(Money(rupees: 500))],
                        financialEffects: [.recordExpense(Money(rupees: 500))],
                        outcomeTemplate: "Simulated loss of ₹500. Cash dropped to {remainingCash}, and no reward ever existed.",
                        learningTakeaway: "Countdown pressure + upfront fee is a classic advance-fee scam pattern."
                    )
                ]
            ),
            NarrativeEvent(
                id: "ev.reward.safe",
                type: .consequence,
                title: "Funds Protected",
                bodyTemplate: "Kabir nods: \"Checking independently stopped manipulation before it cost you a rupee. Remember: report fraud via 1930 in India.\"",
                characterID: "char.kabir",
                nextEventID: "ev.reward.complete"
            ),
            NarrativeEvent(
                id: "ev.reward.risk",
                type: .consequence,
                title: "Understanding the Trap",
                bodyTemplate: "Kabir explains: \"Scammers create urgency so victims skip checking. Always treat upfront fees to claim prizes as a major red flag.\"",
                characterID: "char.kabir",
                nextEventID: "ev.reward.complete"
            ),
            NarrativeEvent(
                id: "ev.reward.complete",
                type: .completion,
                title: "Investigation Complete",
                bodyTemplate: "Finished with {remainingCash} cash and stability score {currentScore}/100.",
                characterID: "char.narrator",
                isTerminal: true
            )
        ]
    )

    // MARK: - Scenario 3: GROW / RIPPLE (Advanced, prerequisite: story.first_ten_thousand)

    public static let compoundingCrossroadsStory = NarrativeScenario(
        id: "story.compounding_crossroads",
        title: "The Compounding Crossroads",
        summary: "Unlocked after 'The First ₹10,000'. Decide how to grow your remaining reserve over time.",
        world: .grow,
        category: .savingsAndGrowth,
        difficulty: .advanced,
        version: 1,
        metadata: NarrativeScenarioMetadata(
            estimatedMinutes: 4,
            learningObjectives: [
                "Understand how time and compounding amplify consistent saving.",
                "Recognize why real returns matter after inflation."
            ],
            conceptIDs: ["concept.compound_interest", "concept.inflation"],
            prerequisiteScenarioIDs: ["story.first_ten_thousand"],
            tags: ["Compounding", "Inflation", "Long-Term"]
        ),
        characterIDs: ["char.narrator", "char.kabir"],
        entryEventID: "ev.grow.intro",
        events: [
            NarrativeEvent(
                id: "ev.grow.intro",
                type: .decision,
                title: "Putting Money to Work",
                bodyTemplate: "You currently hold {savingsBalance} in savings and {remainingCash} in cash. Kabir asks how you want to approach long-term growth.",
                characterID: "char.kabir",
                choices: [
                    NarrativeChoice(
                        id: "choice.grow.commit",
                        title: "Add ₹1,000 to Long-Term Savings",
                        description: "Strengthen your principal to let compounding work longer.",
                        destinationEventID: "ev.grow.complete",
                        setsFlag: "committed_growth",
                        conditions: [.minimumCash(Money(rupees: 1_000))],
                        financialEffects: [.transferCashToSavings(Money(rupees: 1_000))],
                        outcomeTemplate: "Transferred ₹1,000 to savings. Savings balance is now {savingsBalance}.",
                        learningTakeaway: "Consistent additions compound alongside earlier savings."
                    ),
                    NarrativeChoice(
                        id: "choice.grow.hold_cash",
                        title: "Keep Everything in Cash",
                        description: "Maintain maximum liquidity while observing inflation trade-offs.",
                        destinationEventID: "ev.grow.complete",
                        setsFlag: "held_cash",
                        financialEffects: [],
                        outcomeTemplate: "Cash stays at {remainingCash}. Liquidity is high, though idle cash loses purchasing power to inflation.",
                        learningTakeaway: "Balance short-term liquidity with inflation-aware growth planning."
                    )
                ]
            ),
            NarrativeEvent(
                id: "ev.grow.complete",
                type: .completion,
                title: "Crossroads Complete",
                bodyTemplate: "Final snapshot: {remainingCash} cash, {savingsBalance} savings, stability {currentScore}/100.",
                characterID: "char.narrator",
                isTerminal: true
            )
        ]
    )
}

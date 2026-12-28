import Foundation

/// Dedicated financial-safety and scam-education content reinforcing World 02 — DETECT.
public enum ScamEducationLibrary {
    public static let entries: [ScamEducationEntry] = [
        ScamEducationEntry(
            id: "scam.kyc_phishing",
            title: "Fake KYC & Account Block Alerts",
            scamType: "Phishing / Smishing",
            warningSigns: [
                "Urgent 2-hour or 24-hour account suspension threat.",
                "Unverified sender header or personal mobile number.",
                "Embedded HTTP/unfamiliar verification link."
            ],
            manipulationTactic: "Fear of losing account access forces rushed clicking.",
            potentialConsequence: "Credential theft and unauthorized debits.",
            safeResponse: "Ignore the link, block the sender, and verify KYC status directly inside your official bank app."
        ),
        ScamEducationEntry(
            id: "scam.upi_collect",
            title: "UPI 'Receive Refund' Collect Requests",
            scamType: "Payment-Link / Collect Scam",
            warningSigns: [
                "Asks you to enter your UPI PIN to 'receive' cashback or a refund.",
                "Sent from an unverified personal-style UPI handle.",
                "No matching prior transaction in your official order history."
            ],
            manipulationTactic: "Confusion between incoming credit and outgoing collect authorization.",
            potentialConsequence: "Immediate outgoing debit of the requested amount.",
            safeResponse: "Decline and block the request. Remember: you never enter a UPI PIN to receive money."
        ),
        ScamEducationEntry(
            id: "scam.advance_fee_investment",
            title: "Guaranteed Returns & Advance-Fee Rewards",
            scamType: "Fake Investment / Lottery Scam",
            warningSigns: [
                "Promises of guaranteed high monthly risk-free returns.",
                "Upfront verification or 'release' fee required to unlock a prize.",
                "Countdown timer pressuring instant deposit."
            ],
            manipulationTactic: "Greed paired with scarcity/urgency.",
            potentialConsequence: "Loss of upfront fees followed by escalating demands.",
            safeResponse: "Avoid paying fees to unlock rewards. Verify regulated entities independently and report fraud via India's cybercrime helpline 1930."
        )
    ]
}

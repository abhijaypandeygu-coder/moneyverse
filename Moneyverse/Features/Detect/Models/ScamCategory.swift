import Foundation

/// Scam pattern and legitimacy classifications in DETECT.
public enum ScamCategory: String, Codable, Equatable, Hashable, CaseIterable, Identifiable, Sendable {
    case phishing = "Phishing"
    case impersonation = "Impersonation"
    case fakeInvestment = "Fake Investment"
    case lotteryReward = "Lottery / Reward Scam"
    case paymentLink = "Payment-Link Scam"
    case suspiciousInsufficientEvidence = "Suspicious (Insufficient Evidence)"
    case appearsLegitimate = "Appears Legitimate"

    public var id: String { rawValue }

    public var summary: String {
        switch self {
        case .phishing:
            return "Attempts to steal credentials, OTPs, or personal data via deceptive links or alerts."
        case .impersonation:
            return "Pretends to be a bank, support agent, government body, or known contact."
        case .fakeInvestment:
            return "Promises guaranteed or unrealistic returns with urgency or upfront fees."
        case .lotteryReward:
            return "Claims unexpected winnings or rewards requiring action or payment to unlock."
        case .paymentLink:
            return "Uses misleading collect requests or refund links to trick users into paying."
        case .suspiciousInsufficientEvidence:
            return "Shows potential anomalies that require independent verification before acting."
        case .appearsLegitimate:
            return "Contains no deceptive links, credential requests, or manipulation tactics."
        }
    }

    public var systemImage: String {
        switch self {
        case .phishing: return "link.badge.plus"
        case .impersonation: return "person.fill.questionmark"
        case .fakeInvestment: return "chart.line.uptrend.xyaxis"
        case .lotteryReward: return "gift.fill"
        case .paymentLink: return "qrcode.viewfinder"
        case .suspiciousInsufficientEvidence: return "magnifyingglass.circle.fill"
        case .appearsLegitimate: return "checkmark.shield.fill"
        }
    }
}

public enum DetectDifficulty: Int, Codable, Equatable, CaseIterable, Sendable {
    case recognise = 1
    case investigate = 2
    case differentiate = 3
    case decide = 4
    case master = 5

    public var label: String {
        switch self {
        case .recognise: return "Level 1 • Recognise"
        case .investigate: return "Level 2 • Investigate"
        case .differentiate: return "Level 3 • Differentiate"
        case .decide: return "Level 4 • Decide"
        case .master: return "Level 5 • Master"
        }
    }
}

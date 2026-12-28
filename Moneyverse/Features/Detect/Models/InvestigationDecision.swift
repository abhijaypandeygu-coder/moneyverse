import Foundation

/// Action choices available after investigating and classifying a message.
public enum DetectResponseType: String, Codable, Equatable, CaseIterable, Identifiable, Sendable {
    case ignore = "Ignore Message"
    case investigateFurther = "Investigate & Verify Independently"
    case reportOrBlock = "Report & Block Sender"
    case safeResponse = "Respond Safely (Official Channel)"
    case unsafeEngage = "Click Link / Approve Request (Simulated Risk)"

    public var id: String { rawValue }

    public var description: String {
        switch self {
        case .ignore:
            return "Take no action, share nothing, and avoid interacting with the message."
        case .investigateFurther:
            return "Pause and verify the claim through an independently obtained official channel."
        case .reportOrBlock:
            return "Simulate blocking the sender and reporting the suspicious communication."
        case .safeResponse:
            return "Verify directly inside your official app or trusted contact without using message links."
        case .unsafeEngage:
            return "Hypothetical unsafe choice demonstrating potential financial loss in this simulation."
        }
    }

    public var systemImage: String {
        switch self {
        case .ignore: return "hand.raised.fill"
        case .investigateFurther: return "magnifyingglass"
        case .reportOrBlock: return "shield.slash.fill"
        case .safeResponse: return "checkmark.shield.fill"
        case .unsafeEngage: return "exclamationmark.triangle.fill"
        }
    }

    public var isSafeAction: Bool {
        self != .unsafeEngage
    }
}

public struct InvestigationDecision: Codable, Equatable, Sendable {
    public let responseType: DetectResponseType
    public let optionID: String

    public init(responseType: DetectResponseType, optionID: String) {
        self.responseType = responseType
        self.optionID = optionID
    }
}

import Foundation

/// Communication channel through which a simulated DETECT message arrives.
public enum MessageChannel: String, Codable, Equatable, CaseIterable, Sendable {
    case sms = "SMS"
    case email = "Email"
    case upiRequest = "UPI Request"
    case rewardOffer = "Reward / Offer"

    public var systemImage: String {
        switch self {
        case .sms: return "message.fill"
        case .email: return "envelope.fill"
        case .upiRequest: return "indianrupeesign.arrow.circlepath"
        case .rewardOffer: return "gift.fill"
        }
    }
}

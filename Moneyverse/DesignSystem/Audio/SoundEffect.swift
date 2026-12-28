import Foundation

/// Semantic audio and haptic cues used across MONEYVERSE interactions.
public enum SoundEffect: String, CaseIterable, Sendable {
    case tap
    case confirm
    case coinTransfer
    case ripple
    case success
    case warning
    case levelComplete

    /// Tone frequencies (Hz) synthesized procedurally so no external audio files are required.
    public var frequencies: [Double] {
        switch self {
        case .tap:
            return [520]
        case .confirm:
            return [440, 554.37]
        case .coinTransfer:
            return [880, 1174.66]
        case .ripple:
            return [329.63, 493.88]
        case .success:
            return [523.25, 659.25, 783.99]
        case .warning:
            return [261.63, 220]
        case .levelComplete:
            return [523.25, 659.25, 783.99, 1046.50]
        }
    }

    public var noteDuration: Double {
        switch self {
        case .tap: return 0.045
        case .confirm: return 0.09
        case .coinTransfer: return 0.08
        case .ripple: return 0.16
        case .success: return 0.11
        case .warning: return 0.14
        case .levelComplete: return 0.13
        }
    }

    public var gain: Float {
        switch self {
        case .tap: return 0.08
        case .confirm: return 0.12
        case .coinTransfer: return 0.14
        case .ripple: return 0.14
        case .success: return 0.15
        case .warning: return 0.13
        case .levelComplete: return 0.16
        }
    }
}

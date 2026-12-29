import AVFoundation
import Observation
import SwiftUI

// MARK: - Offline Audio Narration

/// Offline text-to-speech narrator for LEARN and STORIES Reels using Apple's built-in
/// `AVSpeechSynthesizer` — zero external audio files and zero internet required.
@MainActor
@Observable
public final class ReelSpeechNarrator: NSObject {
    public private(set) var activeCardID: String?
    public private(set) var isSpeaking = false

    private let synthesizer = AVSpeechSynthesizer()

    public override init() {
        super.init()
        synthesizer.delegate = self
    }

    public func toggle(cardID: String, text: String, speechLocale: String = "en-IN") {
        if activeCardID == cardID && isSpeaking {
            stop()
            return
        }
        stop()

        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: .duckOthers)
        try? session.setActive(true)
        #endif

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: speechLocale)
            ?? AVSpeechSynthesisVoice(language: "en-IN")
            ?? AVSpeechSynthesisVoice(language: "en-US")
        utterance.volume = 1.0
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.96
        utterance.pitchMultiplier = 1.02

        activeCardID = cardID
        isSpeaking = true
        synthesizer.speak(utterance)
    }

    public func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
        activeCardID = nil
    }
}

extension ReelSpeechNarrator: AVSpeechSynthesizerDelegate {
    nonisolated public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = false
            self.activeCardID = nil
        }
    }

    nonisolated public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = false
            self.activeCardID = nil
        }
    }
}

// MARK: - Unique Reel Animation Registry

/// Deterministic Scene 1 concept animations covering all 24 LEARN Reels and 3 STORIES Reels.
public enum ReelAnimationKind: String, CaseIterable, Sendable, Hashable {
    // Lessons (7)
    case phishingRadar
    case upiPinDirection
    case verificationOrbit
    case compoundBars
    case inflationWave
    case forkPaths
    case dominoRipples

    // Financial Concepts (14)
    case tradeoffBalanceScale
    case liquiditySpeedLanes
    case timeValueClockCurve
    case compoundSnowballRings
    case inflationPriceEscalator
    case purchasingPowerShrink
    case realReturnBridge
    case netWorthLedger
    case hookedEnvelope
    case maskSpoofReveal
    case emotionTriggerDial
    case upiGatekeeperArch
    case advanceFeeTrap
    case otpVaultDigits

    // Scam Alerts (3)
    case kycAlertMockup
    case upiRefundAlertMockup
    case guaranteedReturnsMockup

    // Stories (3)
    case storyFirstTenThousand
    case storyUrgentReward
    case storyCompoundingCrossroads

    /// Deterministically assigns a unique Scene 1 animation to every LEARN and Story Reel by ID.
    public static func resolve(id: String, world: WorldIdentifier, index: Int) -> ReelAnimationKind {
        switch id {
        // Lessons (7)
        case "lesson.phishing_indicators": return .phishingRadar
        case "lesson.upi_safety": return .upiPinDirection
        case "lesson.independent_verification": return .verificationOrbit
        case "lesson.compound_interest": return .compoundBars
        case "lesson.inflation_purchasing_power": return .inflationWave
        case "lesson.opportunity_cost": return .forkPaths
        case "lesson.delayed_consequences": return .dominoRipples

        // Financial Concepts (14)
        case "concept.opportunity_cost": return .tradeoffBalanceScale
        case "concept.liquidity": return .liquiditySpeedLanes
        case "concept.time_value": return .timeValueClockCurve
        case "concept.compound_interest": return .compoundSnowballRings
        case "concept.inflation": return .inflationPriceEscalator
        case "concept.purchasing_power": return .purchasingPowerShrink
        case "concept.real_return": return .realReturnBridge
        case "concept.net_worth": return .netWorthLedger
        case "concept.phishing": return .hookedEnvelope
        case "concept.impersonation": return .maskSpoofReveal
        case "concept.social_engineering": return .emotionTriggerDial
        case "concept.upi": return .upiGatekeeperArch
        case "concept.fraudulent_payment_request": return .advanceFeeTrap
        case "concept.otp": return .otpVaultDigits

        // Scam Alerts (3)
        case "scam.kyc_phishing": return .kycAlertMockup
        case "scam.upi_collect": return .upiRefundAlertMockup
        case "scam.advance_fee_investment": return .guaranteedReturnsMockup

        // Stories (3)
        case "story.first_ten_thousand": return .storyFirstTenThousand
        case "story.urgent_reward": return .storyUrgentReward
        case "story.compounding_crossroads": return .storyCompoundingCrossroads

        default:
            return worldFallback(for: world)
        }
    }

    private static func worldFallback(for world: WorldIdentifier) -> ReelAnimationKind {
        switch world {
        case .detect: return .phishingRadar
        case .grow: return .compoundBars
        case .ripple: return .forkPaths
        case .survive: return .storyFirstTenThousand
        }
    }
}

// MARK: - Dispatcher View

/// Organized custom vector illustration view giving every LEARN & STORIES Reel its own signature animation.
public struct ReelVectorArtworkView: View {
    private let kind: ReelAnimationKind
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(id: String, world: WorldIdentifier, index: Int = 0) {
        self.kind = ReelAnimationKind.resolve(id: id, world: world, index: index)
    }

    public init(world: WorldIdentifier) {
        self.kind = ReelAnimationKind.resolve(id: "", world: world, index: 0)
    }

    public var body: some View {
        ZStack {
            switch kind {
            // Lessons (7)
            case .phishingRadar:
                PhishingRadarVector()
            case .upiPinDirection:
                UpiPinDirectionVector()
            case .verificationOrbit:
                VerificationOrbitVector()
            case .compoundBars:
                CompoundBarsVector()
            case .inflationWave:
                InflationWaveVector()
            case .forkPaths:
                ForkPathsVector()
            case .dominoRipples:
                DominoRipplesVector()

            // Financial Concepts (14)
            case .tradeoffBalanceScale:
                TradeoffBalanceScaleVector()
            case .liquiditySpeedLanes:
                LiquiditySpeedLanesVector()
            case .timeValueClockCurve:
                TimeValueClockCurveVector()
            case .compoundSnowballRings:
                CompoundSnowballRingsVector()
            case .inflationPriceEscalator:
                InflationPriceEscalatorVector()
            case .purchasingPowerShrink:
                PurchasingPowerShrinkVector()
            case .realReturnBridge:
                RealReturnBridgeVector()
            case .netWorthLedger:
                NetWorthLedgerVector()
            case .hookedEnvelope:
                HookedEnvelopeVector()
            case .maskSpoofReveal:
                MaskSpoofRevealVector()
            case .emotionTriggerDial:
                EmotionTriggerDialVector()
            case .upiGatekeeperArch:
                UpiGatekeeperArchVector()
            case .advanceFeeTrap:
                AdvanceFeeTrapVector()
            case .otpVaultDigits:
                OtpVaultDigitsVector()

            // Scam Alerts (3)
            case .kycAlertMockup:
                KycAlertMockupVector()
            case .upiRefundAlertMockup:
                UpiRefundAlertMockupVector()
            case .guaranteedReturnsMockup:
                GuaranteedReturnsMockupVector()

            // Stories (3)
            case .storyFirstTenThousand:
                StoryFirstTenThousandVector()
            case .storyUrgentReward:
                StoryUrgentRewardVector()
            case .storyCompoundingCrossroads:
                StoryCompoundingCrossroadsVector()
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .frame(width: 240, height: 220)
        .opacity(reduceMotion ? 1.0 : 1.0)
        .accessibilityHidden(true)
    }
}

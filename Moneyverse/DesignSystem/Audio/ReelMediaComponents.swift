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

/// Seven distinct, choreographed vector animations so no two Reels look the same.
public enum ReelAnimationKind: Int, CaseIterable, Sendable {
    case radarSweep = 0
    case shieldLock = 1
    case signalOrbit = 2
    case compoundBars = 3
    case inflationWave = 4
    case forkPaths = 5
    case dominoRipples = 6

    /// Deterministically assigns a unique animation to each Reel by ID and feed index.
    public static func resolve(id: String, world: WorldIdentifier, index: Int) -> ReelAnimationKind {
        switch id {
        case "lesson.phishing_indicators": return .radarSweep
        case "lesson.upi_safety": return .shieldLock
        case "lesson.independent_verification": return .signalOrbit
        case "lesson.compound_interest": return .compoundBars
        case "lesson.inflation_purchasing_power": return .inflationWave
        case "lesson.opportunity_cost": return .forkPaths
        case "lesson.delayed_consequences": return .dominoRipples
        default:
            let all = ReelAnimationKind.allCases
            return all[(abs(index) + worldOffset(for: world)) % all.count]
        }
    }

    private static func worldOffset(for world: WorldIdentifier) -> Int {
        switch world {
        case .detect: return 0
        case .grow: return 3
        case .ripple: return 5
        case .survive: return 2
        }
    }
}

// MARK: - Dispatcher View

/// Organized custom vector illustration view giving every LEARN & STORIES Reel its own signature animation.
public struct ReelVectorArtworkView: View {
    private let kind: ReelAnimationKind

    public init(id: String, world: WorldIdentifier, index: Int = 0) {
        self.kind = ReelAnimationKind.resolve(id: id, world: world, index: index)
    }

    public init(world: WorldIdentifier) {
        self.kind = ReelAnimationKind.resolve(id: "", world: world, index: 0)
    }

    public var body: some View {
        ZStack {
            switch kind {
            case .radarSweep:
                RadarSweepVector()
            case .shieldLock:
                ShieldLockVector()
            case .signalOrbit:
                SignalOrbitVector()
            case .compoundBars:
                CompoundBarsVector()
            case .inflationWave:
                InflationWaveVector()
            case .forkPaths:
                ForkPathsVector()
            case .dominoRipples:
                DominoRipplesVector()
            }
        }
        .frame(width: 240, height: 220)
        .accessibilityHidden(true)
    }
}

// MARK: - 1. Phishing Radar Sweep

private struct RadarSweepVector: View {
    @State private var angle: Double = 0
    @State private var blip = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { ring in
                Circle()
                    .stroke(BrandColors.riskCoral.opacity(0.26 - Double(ring) * 0.06), lineWidth: 1.6)
                    .frame(width: CGFloat(78 + ring * 56), height: CGFloat(78 + ring * 56))
            }

            Circle()
                .trim(from: 0, to: 0.25)
                .stroke(
                    LinearGradient(colors: [BrandColors.gold, .clear], startPoint: .leading, endPoint: .trailing),
                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                )
                .frame(width: 190, height: 190)
                .rotationEffect(.degrees(reduceMotion ? 0 : angle))

            Circle()
                .fill(BrandColors.riskCoral)
                .frame(width: 12, height: 12)
                .shadow(color: BrandColors.riskCoral, radius: 8)
                .offset(x: 56, y: -38)
                .opacity(reduceMotion ? 1 : (blip ? 1.0 : 0.2))
                .scaleEffect(reduceMotion ? 1 : (blip ? 1.2 : 0.7))

            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 40, weight: .semibold))
                .foregroundStyle(BrandColors.gold)
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.linear(duration: 4.5).repeatForever(autoreverses: false)) { angle = 360 }
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) { blip = true }
        }
    }
}

// MARK: - 2. UPI Shield Lock Pulse

private struct ShieldLockVector: View {
    @State private var pulse = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 42, style: .continuous)
                .stroke(BrandColors.positiveGreen.opacity(pulse ? 0.15 : 0.45), lineWidth: 2.5)
                .frame(width: pulse ? 196 : 136, height: pulse ? 196 : 136)

            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .fill(BrandColors.positiveGreen.opacity(0.14))
                .frame(width: 126, height: 126)
                .overlay(
                    RoundedRectangle(cornerRadius: 34, style: .continuous)
                        .stroke(BrandColors.positiveGreen.opacity(0.65), lineWidth: 2)
                )
                .scaleEffect(reduceMotion ? 1 : (pulse ? 1.06 : 0.96))

            Image(systemName: "lock.shield.fill")
                .font(.system(size: 56, weight: .semibold))
                .foregroundStyle(BrandColors.gold)
                .shadow(color: BrandColors.gold.opacity(0.4), radius: 12)
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.9).repeatForever(autoreverses: true)) { pulse = true }
        }
    }
}

// MARK: - 3. Independent Verification Signal Orbit

private struct SignalOrbitVector: View {
    @State private var outerAngle: Double = 0
    @State private var innerAngle: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Ellipse()
                .stroke(BrandColors.gold.opacity(0.45), style: StrokeStyle(lineWidth: 2.5, dash: [8, 8]))
                .frame(width: 204, height: 92)
                .rotationEffect(.degrees(reduceMotion ? 22 : outerAngle))

            Ellipse()
                .stroke(BrandColors.positiveGreen.opacity(0.45), lineWidth: 2.5)
                .frame(width: 168, height: 74)
                .rotationEffect(.degrees(reduceMotion ? -28 : innerAngle))

            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 58, weight: .semibold))
                .foregroundStyle(BrandColors.positiveGreen)
                .shadow(color: BrandColors.positiveGreen.opacity(0.45), radius: 14)
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.linear(duration: 11).repeatForever(autoreverses: false)) { outerAngle = 360 }
            withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) { innerAngle = -360 }
        }
    }
}

// MARK: - 4. Compound Interest Rising Bars + Curve

private struct CompoundBarsVector: View {
    @State private var grow = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            HStack(alignment: .bottom, spacing: 14) {
                ForEach(0..<5, id: \.self) { idx in
                    let target = CGFloat(34 + idx * idx * 10)
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [BrandColors.positiveGreen, BrandColors.positiveGreen.opacity(0.2)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 24, height: reduceMotion ? target : (grow ? target : target * 0.65))
                }
            }
            .offset(y: 16)

            Path { path in
                path.move(to: CGPoint(x: 24, y: 174))
                path.addCurve(
                    to: CGPoint(x: 214, y: 36),
                    control1: CGPoint(x: 96, y: 158),
                    control2: CGPoint(x: 166, y: 108)
                )
            }
            .trim(from: 0, to: reduceMotion ? 1 : (grow ? 1 : 0.35))
            .stroke(BrandColors.gold, style: StrokeStyle(lineWidth: 5, lineCap: .round))
            .shadow(color: BrandColors.gold.opacity(0.55), radius: 8)
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) { grow = true }
        }
    }
}

// MARK: - 5. Inflation Purchasing-Power Wave

private struct InflationWaveVector: View {
    @State private var shift = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            // Nominal value gently climbing
            Path { path in
                path.move(to: CGPoint(x: 22, y: 140))
                path.addCurve(to: CGPoint(x: 218, y: 66), control1: CGPoint(x: 90, y: 124), control2: CGPoint(x: 150, y: 80))
            }
            .stroke(BrandColors.gold, style: StrokeStyle(lineWidth: 4, lineCap: .round))
            .offset(y: reduceMotion ? 0 : (shift ? -8 : 6))

            // Real purchasing power gently declining
            Path { path in
                path.move(to: CGPoint(x: 22, y: 98))
                path.addCurve(to: CGPoint(x: 218, y: 166), control1: CGPoint(x: 90, y: 112), control2: CGPoint(x: 150, y: 144))
            }
            .stroke(BrandColors.riskCoral, style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [8, 6]))
            .offset(y: reduceMotion ? 0 : (shift ? 8 : -6))

            VStack(spacing: 4) {
                Text("NOMINAL")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(BrandColors.gold)
                Text("vs")
                    .font(.caption2)
                    .foregroundStyle(BrandColors.ivory.opacity(0.6))
                Text("REAL")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(BrandColors.riskCoral)
            }
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true)) { shift = true }
        }
    }
}

// MARK: - 6. Opportunity Cost Forking Paths

private struct ForkPathsVector: View {
    @State private var travel = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Path { path in
                path.move(to: CGPoint(x: 40, y: 110))
                path.addCurve(to: CGPoint(x: 198, y: 48), control1: CGPoint(x: 110, y: 110), control2: CGPoint(x: 130, y: 48))
                path.move(to: CGPoint(x: 40, y: 110))
                path.addCurve(to: CGPoint(x: 198, y: 172), control1: CGPoint(x: 110, y: 110), control2: CGPoint(x: 130, y: 172))
            }
            .stroke(BrandColors.gold.opacity(0.6), style: StrokeStyle(lineWidth: 3.5, lineCap: .round))

            Circle()
                .fill(BrandColors.gold)
                .frame(width: 22, height: 22)
                .position(x: 40, y: 110)

            Circle()
                .fill(BrandColors.positiveGreen)
                .frame(width: travel ? 26 : 18, height: travel ? 26 : 18)
                .shadow(color: BrandColors.positiveGreen.opacity(0.6), radius: 10)
                .position(x: 198, y: 48)

            Circle()
                .fill(BrandColors.riskCoral)
                .frame(width: travel ? 18 : 26, height: travel ? 18 : 26)
                .shadow(color: BrandColors.riskCoral.opacity(0.6), radius: 10)
                .position(x: 198, y: 172)
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) { travel = true }
        }
    }
}

// MARK: - 7. Domino Concentric Ripples

private struct DominoRipplesVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            let t = reduceMotion ? 0.35 : timeline.date.timeIntervalSinceReferenceDate
            ZStack {
                ForEach(0..<4, id: \.self) { index in
                    let phase = reduceMotion
                        ? Double(index) * 0.25
                        : (t * 0.42 + Double(index) * 0.25).truncatingRemainder(dividingBy: 1.0)
                    let size = 36 + CGFloat(phase) * 184
                    let alpha = sin(phase * .pi) * 0.72
                    Circle()
                        .stroke(index.isMultiple(of: 2) ? BrandColors.gold.opacity(alpha) : BrandColors.positiveGreen.opacity(alpha), lineWidth: 2.5)
                        .frame(width: size, height: size)
                }

                Circle()
                    .fill(BrandColors.gold)
                    .frame(width: 24, height: 24)
                    .shadow(color: BrandColors.gold.opacity(0.65), radius: 10)
            }
        }
    }
}

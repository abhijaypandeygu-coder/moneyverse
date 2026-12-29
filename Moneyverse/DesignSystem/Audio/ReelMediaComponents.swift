import AVFoundation
import Observation
import SwiftUI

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

    public func toggle(cardID: String, text: String) {
        if activeCardID == cardID && isSpeaking {
            stop()
            return
        }
        stop()

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-IN")
            ?? AVSpeechSynthesisVoice(language: "en-US")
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

/// Custom animated vector artwork tailored to each MONEYVERSE world for LEARN & STORIES Reels.
public struct ReelVectorArtworkView: View {
    private let world: WorldIdentifier
    @State private var pulse = false
    @State private var sweep: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(world: WorldIdentifier) {
        self.world = world
    }

    public var body: some View {
        ZStack {
            switch world {
            case .detect:
                detectRadarVector
            case .grow:
                growCompoundVector
            case .ripple:
                rippleBranchesVector
            case .survive:
                detectRadarVector
            }
        }
        .frame(width: 240, height: 240)
        .accessibilityHidden(true)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                pulse = true
            }
            withAnimation(.linear(duration: 8.0).repeatForever(autoreverses: false)) {
                sweep = 360
            }
        }
    }

    private var detectRadarVector: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { ring in
                Circle()
                    .stroke(BrandColors.riskCoral.opacity(0.28 - Double(ring) * 0.06), lineWidth: 2)
                    .frame(width: CGFloat(100 + ring * 58), height: CGFloat(100 + ring * 58))
                    .scaleEffect(pulse ? 1.05 : 0.94)
            }

            Circle()
                .trim(from: 0.0, to: 0.24)
                .stroke(
                    LinearGradient(colors: [BrandColors.gold, .clear], startPoint: .leading, endPoint: .trailing),
                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                )
                .frame(width: 190, height: 190)
                .rotationEffect(.degrees(reduceMotion ? 0 : sweep))

            Image(systemName: "shield.lefthalf.filled.badge.checkmark")
                .font(.system(size: 54, weight: .semibold))
                .foregroundStyle(
                    LinearGradient(colors: [BrandColors.gold, BrandColors.secondaryGold], startPoint: .top, endPoint: .bottom)
                )
                .shadow(color: BrandColors.gold.opacity(0.35), radius: 14)
        }
    }

    private var growCompoundVector: some View {
        ZStack {
            // Rising bars vector
            HStack(alignment: .bottom, spacing: 14) {
                ForEach(0..<5, id: \.self) { idx in
                    let baseHeight = CGFloat(38 + idx * idx * 10)
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [BrandColors.positiveGreen, BrandColors.positiveGreen.opacity(0.22)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 24, height: pulse ? baseHeight + CGFloat(idx * 3) : baseHeight)
                }
            }
            .offset(y: 18)

            // Smooth rising curve overlay
            Path { path in
                path.move(to: CGPoint(x: 24, y: 178))
                path.addCurve(
                    to: CGPoint(x: 214, y: 42),
                    control1: CGPoint(x: 96, y: 162),
                    control2: CGPoint(x: 166, y: 112)
                )
            }
            .stroke(BrandColors.gold, style: StrokeStyle(lineWidth: 5, lineCap: .round))
            .shadow(color: BrandColors.gold.opacity(0.5), radius: 8)

            Circle()
                .fill(BrandColors.gold)
                .frame(width: 14, height: 14)
                .shadow(color: BrandColors.gold.opacity(0.8), radius: 8)
                .position(x: 214, y: 42)
                .scaleEffect(pulse ? 1.25 : 0.9)
        }
    }

    private var rippleBranchesVector: some View {
        ZStack {
            // Connecting branching lines
            Path { path in
                path.move(to: CGPoint(x: 42, y: 120))
                path.addCurve(to: CGPoint(x: 196, y: 58), control1: CGPoint(x: 108, y: 120), control2: CGPoint(x: 126, y: 58))
                path.move(to: CGPoint(x: 42, y: 120))
                path.addCurve(to: CGPoint(x: 196, y: 182), control1: CGPoint(x: 108, y: 120), control2: CGPoint(x: 126, y: 182))
                path.move(to: CGPoint(x: 42, y: 120))
                path.addLine(to: CGPoint(x: 196, y: 120))
            }
            .stroke(BrandColors.gold.opacity(0.55), style: StrokeStyle(lineWidth: 3, lineCap: .round))

            // Origin ripple halo
            Circle()
                .stroke(BrandColors.gold.opacity(0.3), lineWidth: 2)
                .frame(width: pulse ? 76 : 44, height: pulse ? 76 : 44)
                .position(x: 42, y: 120)

            // Decision origin node
            Circle()
                .fill(BrandColors.gold)
                .frame(width: 22, height: 22)
                .position(x: 42, y: 120)

            // Outcome branch nodes
            Circle().fill(BrandColors.positiveGreen).frame(width: 22, height: 22).position(x: 196, y: 58)
            Circle().fill(BrandColors.gold).frame(width: 18, height: 18).position(x: 196, y: 120)
            Circle().fill(BrandColors.riskCoral).frame(width: 22, height: 22).position(x: 196, y: 182)
        }
    }
}

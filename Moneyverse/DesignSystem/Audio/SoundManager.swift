import Foundation
import Observation

#if canImport(AVFoundation)
import AVFoundation
#endif

#if canImport(UIKit)
import UIKit
#endif

/// Offline procedural sound and haptic feedback manager for MONEYVERSE.
///
/// Synthesizes soft sine-envelope tones on demand via `AVAudioEngine` so the app
/// requires zero bundled audio assets and stays well under the 25 MB size limit.
@MainActor
@Observable
public final class SoundManager {
    public enum Keys {
        public static let soundEnabled = "moneyverse.preferences.soundEnabled"
        public static let hapticsEnabled = "moneyverse.preferences.hapticsEnabled"
    }

    public var isSoundEnabled: Bool {
        didSet { storage.set(isSoundEnabled, forKey: Keys.soundEnabled) }
    }

    public var isHapticsEnabled: Bool {
        didSet { storage.set(isHapticsEnabled, forKey: Keys.hapticsEnabled) }
    }

    private let storage: AppStorageManager

    #if canImport(AVFoundation)
    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    #endif

    public init(storage: AppStorageManager? = nil) {
        let resolvedStorage = storage ?? AppStorageManager()
        self.storage = resolvedStorage

        if resolvedStorage.string(forKey: "moneyverse.preferences.initialized") == nil {
            resolvedStorage.set("true", forKey: "moneyverse.preferences.initialized")
            resolvedStorage.set(true, forKey: Keys.soundEnabled)
            resolvedStorage.set(true, forKey: Keys.hapticsEnabled)
        }

        self.isSoundEnabled = resolvedStorage.bool(forKey: Keys.soundEnabled)
        self.isHapticsEnabled = resolvedStorage.bool(forKey: Keys.hapticsEnabled)
    }

    /// Plays a semantic sound effect and matching haptic feedback if enabled.
    public func play(_ effect: SoundEffect) {
        if isHapticsEnabled {
            triggerHaptic(for: effect)
        }
        if isSoundEnabled {
            playTone(for: effect)
        }
    }

    private func triggerHaptic(for effect: SoundEffect) {
        #if canImport(UIKit)
        switch effect {
        case .tap:
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
        case .confirm, .coinTransfer, .ripple:
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
        case .success, .levelComplete:
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        case .warning:
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.warning)
        }
        #endif
    }

    private func playTone(for effect: SoundEffect) {
        #if canImport(AVFoundation)
        let sampleRate: Double = 44_100
        let noteDuration = effect.noteDuration
        let noteSamples = Int(sampleRate * noteDuration)
        let totalSamples = noteSamples * effect.frequencies.count
        guard totalSamples > 0,
              let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(totalSamples)),
              let channelData = buffer.floatChannelData?[0] else {
            return
        }

        buffer.frameLength = AVAudioFrameCount(totalSamples)
        var sampleIndex = 0
        for frequency in effect.frequencies {
            for i in 0..<noteSamples {
                let t = Double(i) / sampleRate
                let progress = Double(i) / Double(noteSamples)
                // Smooth attack/release envelope to eliminate clicks
                let attack = min(1.0, progress / 0.08)
                let release = min(1.0, (1.0 - progress) / 0.25)
                let envelope = attack * release
                let sample = sin(2.0 * .pi * frequency * t) * envelope * Double(effect.gain)
                channelData[sampleIndex] = Float(sample)
                sampleIndex += 1
            }
        }

        do {
            let engine = audioEngine ?? AVAudioEngine()
            let node = playerNode ?? AVAudioPlayerNode()

            if audioEngine == nil {
                engine.attach(node)
                engine.connect(node, to: engine.mainMixerNode, format: format)
                audioEngine = engine
                playerNode = node
            }

            if !engine.isRunning {
                try engine.start()
            }

            node.stop()
            node.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
            node.play()
        } catch {
            // Gracefully stay silent if simulator/device audio hardware is unavailable.
        }
        #endif
    }
}

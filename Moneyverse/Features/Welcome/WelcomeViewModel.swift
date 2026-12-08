import Foundation
import Observation

/// View model coordinating the Welcome screen's staged entrance and entry action.
@MainActor
@Observable
public final class WelcomeViewModel {
    public private(set) var isLogoVisible = false
    public private(set) var areRingsExpanded = false
    public private(set) var isBreathing = false
    public private(set) var isTaglineVisible = false
    public private(set) var isCTAVisible = false

    private let onEnterUniverse: () -> Void
    private var hasStartedSequence = false

    public init(onEnterUniverse: @escaping () -> Void) {
        self.onEnterUniverse = onEnterUniverse
    }

    /// Triggers the staged welcome entrance sequence, or reveals immediately when Reduce Motion is enabled.
    public func startEntrance(reduceMotion: Bool) async {
        guard !hasStartedSequence else { return }
        hasStartedSequence = true

        if reduceMotion {
            isLogoVisible = true
            areRingsExpanded = true
            isTaglineVisible = true
            isCTAVisible = true
            isBreathing = false
            return
        }

        isLogoVisible = true
        areRingsExpanded = true

        try? await Task.sleep(for: .seconds(AppAnimations.taglineRevealDelay))
        guard !Task.isCancelled else { return }
        isTaglineVisible = true

        try? await Task.sleep(for: .seconds(AppAnimations.ctaRevealDelay - AppAnimations.taglineRevealDelay))
        guard !Task.isCancelled else { return }
        isCTAVisible = true
        isBreathing = true
    }

    public func enterUniverse() {
        onEnterUniverse()
    }
}

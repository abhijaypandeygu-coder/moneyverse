import SwiftUI

/// Reusable, restrained background styles tailored to each MONEYVERSE context.
public enum BackgroundStyle: Equatable, Sendable {
    case welcome
    case dashboard
    case simulation
    case worldIntroduction
    case results
}

/// Adaptive background view that respects Light/Dark appearance and avoids visual clutter.
public struct AdaptiveBackground: View {
    private let style: BackgroundStyle
    @State private var glowExpanded = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(_ style: BackgroundStyle = .dashboard) {
        self.style = style
    }

    public var body: some View {
        ZStack {
            baseColor
                .ignoresSafeArea()

            if let radialAccent {
                RadialGradient(
                    colors: [
                        radialAccent,
                        Color.clear
                    ],
                    center: radialCenter,
                    startRadius: 16,
                    endRadius: glowExpanded ? 540 : 420
                )
                .ignoresSafeArea()
            }

            if style != .simulation {
                AmbientParticleFieldView(
                    density: style == .welcome ? 26 : 16,
                    accentColor: style == .results ? BrandColors.positiveGreen : BrandColors.gold,
                    showRipples: style == .welcome || style == .dashboard || style == .worldIntroduction
                )
                .ignoresSafeArea()
            }
        }
        .accessibilityHidden(true)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 5.5).repeatForever(autoreverses: true)) {
                glowExpanded = true
            }
        }
    }

    private var baseColor: Color {
        switch style {
        case .welcome:
            return BrandColors.navy
        case .dashboard, .simulation, .worldIntroduction, .results:
            return SemanticColors.background
        }
    }

    private var radialAccent: Color? {
        switch style {
        case .welcome:
            return BrandColors.gold.opacity(0.12)
        case .dashboard:
            return BrandColors.gold.opacity(0.05)
        case .simulation:
            return nil
        case .worldIntroduction:
            return BrandColors.gold.opacity(0.08)
        case .results:
            return BrandColors.positiveGreen.opacity(0.08)
        }
    }

    private var radialCenter: UnitPoint {
        switch style {
        case .welcome:
            return .center
        case .dashboard, .worldIntroduction, .results, .simulation:
            return .top
        }
    }
}

public extension View {
    /// Applies a standardized MONEYVERSE `AdaptiveBackground` behind the view.
    func moneyverseBackground(_ style: BackgroundStyle = .dashboard) -> some View {
        background(AdaptiveBackground(style))
    }
}

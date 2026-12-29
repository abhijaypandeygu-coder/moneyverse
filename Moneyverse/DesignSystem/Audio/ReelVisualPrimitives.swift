import SwiftUI

// MARK: - Motion Math Helpers

/// Deterministic phase helpers for `TimelineView`-backed creator explainers.
public enum ReelMotionMath: Sendable {
    /// Returns a smooth `0...1...0` ping-pong value for a given elapsed time.
    public static func pingPong(_ time: Double, speed: Double = 0.45, offset: Double = 0) -> Double {
        let raw = (time * speed + offset).truncatingRemainder(dividingBy: 1.0)
        let normalized = raw < 0 ? raw + 1.0 : raw
        return 0.5 - 0.5 * cos(normalized * .pi * 2.0)
    }

    /// Returns a repeating `0...1` ramp for a given elapsed time.
    public static func loop(_ time: Double, speed: Double = 0.38, offset: Double = 0) -> Double {
        let raw = (time * speed + offset).truncatingRemainder(dividingBy: 1.0)
        return raw < 0 ? raw + 1.0 : raw
    }

    /// Formats a numeric value cleanly for rupee / percent creator counters.
    public static func formatNumber(_ value: Double, decimals: Int = 0) -> String {
        if decimals <= 0 {
            let rounded = Int(value.rounded())
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.locale = Locale(identifier: "en_IN")
            return formatter.string(from: NSNumber(value: rounded)) ?? "\(rounded)"
        }
        return String(format: "%.\(decimals)f", value)
    }
}

// MARK: - Stage & Timeline Wrappers

/// Standardized stage container for Scene 1, Scene 2, and Scene 3 Reel visual explainers.
public struct ReelStageCanvas<Content: View>: View {
    private let width: CGFloat
    private let height: CGFloat
    private let forceLTR: Bool
    private let content: Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        width: CGFloat = 240,
        height: CGFloat = 220,
        forceLTR: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.width = width
        self.height = height
        self.forceLTR = forceLTR
        self.content = content()
    }

    public var body: some View {
        Group {
            if forceLTR {
                content
                    .environment(\.layoutDirection, .leftToRight)
            } else {
                content
            }
        }
        .frame(width: width, height: height)
        .accessibilityHidden(true)
        .opacity(reduceMotion ? 1.0 : 1.0)
    }
}

/// Provides a smooth `0...1` animation phase at 30 fps when motion is allowed,
/// and freezes to a crisp static representative phase when Reduce Motion is enabled.
public struct ReelPulsePhaseView<Content: View>: View {
    private let speed: Double
    private let staticPhase: Double
    private let isPingPong: Bool
    private let content: (Double) -> Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        speed: Double = 0.42,
        staticPhase: Double = 0.85,
        isPingPong: Bool = true,
        @ViewBuilder content: @escaping (Double) -> Content
    ) {
        self.speed = speed
        self.staticPhase = staticPhase
        self.isPingPong = isPingPong
        self.content = content
    }

    public var body: some View {
        if reduceMotion {
            content(staticPhase)
        } else {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let phase = isPingPong
                    ? ReelMotionMath.pingPong(t, speed: speed)
                    : ReelMotionMath.loop(t, speed: speed)
                content(phase)
            }
        }
    }
}

// MARK: - Editorial Chart Backdrop & Metric Pills

/// Subtle dark-studio chart grid with an optional hurdle/baseline guide line.
public struct ReelGridBackdrop: View {
    private let columns: Int
    private let rows: Int
    private let accentColor: Color
    private let thresholdFraction: CGFloat?
    private let thresholdLabel: String?
    private let thresholdColor: Color

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        columns: Int = 5,
        rows: Int = 4,
        accentColor: Color? = nil,
        thresholdFraction: CGFloat? = nil,
        thresholdLabel: String? = nil,
        thresholdColor: Color? = nil
    ) {
        self.columns = max(2, columns)
        self.rows = max(2, rows)
        self.accentColor = accentColor ?? BrandColors.ivory
        self.thresholdFraction = thresholdFraction
        self.thresholdLabel = thresholdLabel
        self.thresholdColor = thresholdColor ?? BrandColors.gold
    }

    public var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .topLeading) {
                Path { path in
                    for c in 0...columns {
                        let x = w * CGFloat(c) / CGFloat(columns)
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: h))
                    }
                    for r in 0...rows {
                        let y = h * CGFloat(r) / CGFloat(rows)
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: w, y: y))
                    }
                }
                .stroke(accentColor.opacity(0.08), lineWidth: 1)

                if let thresholdFraction {
                    let clamped = min(max(thresholdFraction, 0.08), 0.92)
                    let y = h * (1.0 - clamped)
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: w, y: y))
                    }
                    .stroke(
                        thresholdColor.opacity(reduceMotion ? 0.72 : 0.78),
                        style: StrokeStyle(lineWidth: 1.5, dash: [5, 4])
                    )

                    if let thresholdLabel {
                        Text(thresholdLabel)
                            .font(.system(size: 8.5, weight: .bold, design: .rounded))
                            .foregroundStyle(thresholdColor)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(BrandColors.navy.opacity(0.88))
                            .clipShape(Capsule())
                            .position(x: w - 34, y: max(10, y - 9))
                    }
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

/// High-contrast creator callout pill for metrics, badges, and rule tags.
public struct ReelMetricPill: View {
    private let title: String?
    private let value: String
    private let systemImage: String?
    private let accentColor: Color
    private let isFilled: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        title: String? = nil,
        value: String,
        systemImage: String? = nil,
        accentColor: Color? = nil,
        isFilled: Bool = false
    ) {
        self.title = title
        self.value = value
        self.systemImage = systemImage
        self.accentColor = accentColor ?? BrandColors.gold
        self.isFilled = isFilled
    }

    public var body: some View {
        HStack(spacing: 5) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(isFilled ? BrandColors.navy : accentColor)
            }
            if let title {
                Text(title)
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundStyle(isFilled ? BrandColors.navy.opacity(0.8) : BrandColors.mistNeutral)
            }
            Text(value)
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(isFilled ? BrandColors.navy : accentColor)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(isFilled ? accentColor : BrandColors.navyElevated.opacity(0.92))
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(accentColor.opacity(reduceMotion ? 0.55 : 0.65), lineWidth: 1)
        )
        .accessibilityHidden(true)
    }
}

/// Animated tabular-digit counter ticker that settles cleanly when Reduce Motion is enabled.
public struct ReelAnimatedCounterLabel: View {
    private let prefix: String
    private let fromValue: Double
    private let toValue: Double
    private let suffix: String
    private let decimals: Int
    private let progress: Double
    private let accentColor: Color
    private let caption: String?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        prefix: String = "₹",
        fromValue: Double,
        toValue: Double,
        suffix: String = "",
        decimals: Int = 0,
        progress: Double = 1.0,
        accentColor: Color? = nil,
        caption: String? = nil
    ) {
        self.prefix = prefix
        self.fromValue = fromValue
        self.toValue = toValue
        self.suffix = suffix
        self.decimals = decimals
        self.progress = progress
        self.accentColor = accentColor ?? BrandColors.gold
        self.caption = caption
    }

    public var body: some View {
        let clamped = reduceMotion ? 1.0 : min(max(progress, 0.0), 1.0)
        let current = fromValue + (toValue - fromValue) * clamped
        let formatted = ReelMotionMath.formatNumber(current, decimals: decimals)

        VStack(spacing: 2) {
            Text("\(prefix)\(formatted)\(suffix)")
                .font(.system(size: 17, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(accentColor)
            if let caption {
                Text(caption)
                    .font(.system(size: 8.5, weight: .bold, design: .rounded))
                    .tracking(0.6)
                    .foregroundStyle(BrandColors.ivory.opacity(0.76))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(BrandColors.navyElevated.opacity(0.92))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(accentColor.opacity(0.45), lineWidth: 1)
        )
        .accessibilityHidden(true)
    }
}

// MARK: - Bar Races & Speed Lanes

/// Immutable datum describing a bar or speed lane in data-driven Reel explainers.
public struct ReelBarDatum: Identifiable, Sendable, Hashable {
    public let id: String
    public let label: String
    public let fraction: CGFloat
    public let valueText: String
    public let capText: String?
    public let color: Color
    public let isHighlighted: Bool
    public let isLocked: Bool

    public init(
        id: String? = nil,
        label: String,
        fraction: CGFloat,
        valueText: String,
        capText: String? = nil,
        color: Color? = nil,
        isHighlighted: Bool = false,
        isLocked: Bool = false
    ) {
        self.id = id ?? label
        self.label = label
        self.fraction = min(max(fraction, 0.05), 1.0)
        self.valueText = valueText
        self.capText = capText
        self.color = color ?? BrandColors.positiveGreen
        self.isHighlighted = isHighlighted
        self.isLocked = isLocked
    }
}

/// Vertical animated bar chart for compounding steps, inflation escalation, and bar races.
public struct ReelAnimatedBarChart: View {
    private let bars: [ReelBarDatum]
    private let progress: Double
    private let barWidth: CGFloat
    private let maxBarHeight: CGFloat
    private let spacing: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        bars: [ReelBarDatum],
        progress: Double = 1.0,
        barWidth: CGFloat = 28,
        maxBarHeight: CGFloat = 112,
        spacing: CGFloat = 12
    ) {
        self.bars = bars
        self.progress = progress
        self.barWidth = barWidth
        self.maxBarHeight = maxBarHeight
        self.spacing = spacing
    }

    public var body: some View {
        let effectiveProgress = reduceMotion ? 1.0 : (0.35 + 0.65 * min(max(progress, 0.0), 1.0))

        HStack(alignment: .bottom, spacing: spacing) {
            ForEach(bars) { bar in
                let height = max(12, maxBarHeight * bar.fraction * CGFloat(effectiveProgress))
                VStack(spacing: 4) {
                    if let capText = bar.capText {
                        Text(capText)
                            .font(.system(size: 8.5, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(BrandColors.navy)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(BrandColors.gold)
                            .clipShape(Capsule())
                    } else {
                        Text(bar.valueText)
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(bar.isHighlighted ? BrandColors.gold : BrandColors.ivory.opacity(0.85))
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }

                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [bar.color, bar.color.opacity(0.32)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: barWidth, height: height)
                        .overlay(
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .stroke(
                                    bar.isHighlighted ? BrandColors.gold : bar.color.opacity(0.55),
                                    lineWidth: bar.isHighlighted ? 1.6 : 1.0
                                )
                        )
                        .shadow(color: bar.isHighlighted ? bar.color.opacity(0.45) : .clear, radius: 6)

                    Text(bar.label)
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .foregroundStyle(BrandColors.mistNeutral)
                        .lineLimit(1)
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

/// Horizontal speed/comparison lanes for liquidity, nominal vs real bars, and asset shifts.
public struct ReelHorizontalLaneGroup: View {
    private let lanes: [ReelBarDatum]
    private let progress: Double
    private let barHeight: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        lanes: [ReelBarDatum],
        progress: Double = 1.0,
        barHeight: CGFloat = 12
    ) {
        self.lanes = lanes
        self.progress = progress
        self.barHeight = barHeight
    }

    public var body: some View {
        let effectiveProgress = reduceMotion ? 1.0 : (0.3 + 0.7 * min(max(progress, 0.0), 1.0))

        VStack(alignment: .leading, spacing: 10) {
            ForEach(lanes) { lane in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        HStack(spacing: 4) {
                            if lane.isLocked {
                                Image(systemName: "lock.fill")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(lane.color)
                            }
                            Text(lane.label)
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundStyle(BrandColors.ivory)
                        }
                        Spacer(minLength: 6)
                        Text(lane.valueText)
                            .font(.system(size: 10, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(lane.color)
                    }

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.white.opacity(0.10))
                                .frame(height: barHeight)

                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [lane.color.opacity(0.75), lane.color],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(
                                    width: max(12, geo.size.width * lane.fraction * CGFloat(effectiveProgress)),
                                    height: barHeight
                                )
                        }
                    }
                    .frame(height: barHeight)
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

// MARK: - Dual Curve & Gauge Primitives

/// Normalized dual-curve chart (`0...1` coordinates in LTR) with trim animation & gap fill.
public struct ReelDualCurveChart: View {
    private let primaryPoints: [CGPoint]
    private let secondaryPoints: [CGPoint]
    private let primaryColor: Color
    private let secondaryColor: Color
    private let secondaryDashed: Bool
    private let fillDivergence: Bool
    private let progress: Double
    private let hurdleFraction: CGFloat?
    private let hurdleLabel: String?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        primaryPoints: [CGPoint],
        secondaryPoints: [CGPoint] = [],
        primaryColor: Color? = nil,
        secondaryColor: Color? = nil,
        secondaryDashed: Bool = true,
        fillDivergence: Bool = true,
        progress: Double = 1.0,
        hurdleFraction: CGFloat? = nil,
        hurdleLabel: String? = nil
    ) {
        self.primaryPoints = primaryPoints
        self.secondaryPoints = secondaryPoints
        self.primaryColor = primaryColor ?? BrandColors.gold
        self.secondaryColor = secondaryColor ?? BrandColors.riskCoral
        self.secondaryDashed = secondaryDashed
        self.fillDivergence = fillDivergence
        self.progress = progress
        self.hurdleFraction = hurdleFraction
        self.hurdleLabel = hurdleLabel
    }

    public var body: some View {
        let trimEnd = reduceMotion ? 1.0 : (0.28 + 0.72 * min(max(progress, 0.0), 1.0))

        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                ReelGridBackdrop(
                    columns: 4,
                    rows: 3,
                    thresholdFraction: hurdleFraction,
                    thresholdLabel: hurdleLabel,
                    thresholdColor: BrandColors.gold
                )

                if fillDivergence && primaryPoints.count >= 2 && secondaryPoints.count >= 2 {
                    divergenceAreaPath(in: CGSize(width: w, height: h))
                        .fill(
                            LinearGradient(
                                colors: [primaryColor.opacity(0.22), secondaryColor.opacity(0.18)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .opacity(trimEnd)
                }

                if primaryPoints.count >= 2 {
                    smoothPath(points: primaryPoints, in: CGSize(width: w, height: h))
                        .trim(from: 0, to: trimEnd)
                        .stroke(primaryColor, style: StrokeStyle(lineWidth: 3.5, lineCap: .round, lineJoin: .round))
                        .shadow(color: primaryColor.opacity(0.45), radius: 6)

                    if let last = primaryPoints.last {
                        Circle()
                            .fill(primaryColor)
                            .frame(width: 9, height: 9)
                            .shadow(color: primaryColor, radius: 5)
                            .position(x: last.x * w, y: (1.0 - last.y) * h)
                            .opacity(trimEnd > 0.85 ? 1 : 0.35)
                    }
                }

                if secondaryPoints.count >= 2 {
                    let style = secondaryDashed
                        ? StrokeStyle(lineWidth: 3.0, lineCap: .round, dash: [6, 5])
                        : StrokeStyle(lineWidth: 3.0, lineCap: .round, lineJoin: .round)

                    smoothPath(points: secondaryPoints, in: CGSize(width: w, height: h))
                        .trim(from: 0, to: trimEnd)
                        .stroke(secondaryColor, style: style)

                    if let last = secondaryPoints.last {
                        Circle()
                            .fill(secondaryColor)
                            .frame(width: 8, height: 8)
                            .position(x: last.x * w, y: (1.0 - last.y) * h)
                            .opacity(trimEnd > 0.85 ? 1 : 0.35)
                    }
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }

    private func smoothPath(points: [CGPoint], in size: CGSize) -> Path {
        Path { path in
            let mapped = points.map { CGPoint(x: $0.x * size.width, y: (1.0 - $0.y) * size.height) }
            guard let first = mapped.first else { return }
            path.move(to: first)
            for idx in 1..<mapped.count {
                let prev = mapped[idx - 1]
                let curr = mapped[idx]
                let midX = (prev.x + curr.x) * 0.5
                path.addCurve(
                    to: curr,
                    control1: CGPoint(x: midX, y: prev.y),
                    control2: CGPoint(x: midX, y: curr.y)
                )
            }
        }
    }

    private func divergenceAreaPath(in size: CGSize) -> Path {
        Path { path in
            let top = primaryPoints.map { CGPoint(x: $0.x * size.width, y: (1.0 - $0.y) * size.height) }
            let bottom = secondaryPoints.map { CGPoint(x: $0.x * size.width, y: (1.0 - $0.y) * size.height) }
            guard let firstTop = top.first else { return }
            path.move(to: firstTop)
            for pt in top.dropFirst() {
                path.addLine(to: pt)
            }
            for pt in bottom.reversed() {
                path.addLine(to: pt)
            }
            path.closeSubpath()
        }
    }
}

/// Semi-circular gauge dial with animated needle sweep and center readout.
public struct ReelGaugeNeedleDial: View {
    private let needleFraction: Double
    private let valueLabel: String
    private let caption: String
    private let positiveColor: Color
    private let negativeColor: Color
    private let progress: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        needleFraction: Double,
        valueLabel: String,
        caption: String,
        positiveColor: Color? = nil,
        negativeColor: Color? = nil,
        progress: Double = 1.0
    ) {
        self.needleFraction = min(max(needleFraction, 0.0), 1.0)
        self.valueLabel = valueLabel
        self.caption = caption
        self.positiveColor = positiveColor ?? BrandColors.positiveGreen
        self.negativeColor = negativeColor ?? BrandColors.riskCoral
        self.progress = progress
    }

    public var body: some View {
        let effective = reduceMotion ? needleFraction : (0.5 + (needleFraction - 0.5) * min(max(progress, 0.0), 1.0))
        let angleDegrees = -90.0 + effective * 180.0

        ZStack {
            Circle()
                .trim(from: 0.5, to: 0.75)
                .stroke(negativeColor.opacity(0.75), style: StrokeStyle(lineWidth: 11, lineCap: .round))
                .frame(width: 146, height: 146)

            Circle()
                .trim(from: 0.75, to: 1.0)
                .stroke(positiveColor.opacity(0.75), style: StrokeStyle(lineWidth: 11, lineCap: .round))
                .frame(width: 146, height: 146)

            Capsule()
                .fill(BrandColors.gold)
                .frame(width: 4, height: 52)
                .offset(y: -26)
                .rotationEffect(.degrees(angleDegrees))
                .shadow(color: BrandColors.gold.opacity(0.6), radius: 5)

            Circle()
                .fill(BrandColors.ivory)
                .frame(width: 14, height: 14)

            VStack(spacing: 2) {
                Text(valueLabel)
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(needleFraction < 0.5 ? negativeColor : positiveColor)
                Text(caption)
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundStyle(BrandColors.mistNeutral)
            }
            .offset(y: 28)
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

// MARK: - Choice, Balance & Flow Primitives

/// Animated balance scale comparing two competing financial choices or Asset vs Liability.
public struct ReelBalanceScaleView: View {
    private let leftTitle: String
    private let leftIcon: String
    private let leftColor: Color
    private let rightTitle: String
    private let rightIcon: String
    private let rightColor: Color
    private let tiltDegrees: Double
    private let progress: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        leftTitle: String,
        leftIcon: String,
        leftColor: Color? = nil,
        rightTitle: String,
        rightIcon: String,
        rightColor: Color? = nil,
        tiltDegrees: Double = -8,
        progress: Double = 1.0
    ) {
        self.leftTitle = leftTitle
        self.leftIcon = leftIcon
        self.leftColor = leftColor ?? BrandColors.riskCoral
        self.rightTitle = rightTitle
        self.rightIcon = rightIcon
        self.rightColor = rightColor ?? BrandColors.positiveGreen
        self.tiltDegrees = tiltDegrees
        self.progress = progress
    }

    public var body: some View {
        let currentTilt = reduceMotion ? tiltDegrees : tiltDegrees * (0.4 + 0.6 * sin(progress * .pi))

        VStack(spacing: 8) {
            ZStack {
                // Fulcrum beam
                Capsule()
                    .fill(BrandColors.gold)
                    .frame(width: 176, height: 4)
                    .rotationEffect(.degrees(currentTilt))

                // Left pan
                scalePan(title: leftTitle, icon: leftIcon, color: leftColor)
                    .offset(x: -72, y: CGFloat(-currentTilt * 1.4))

                // Right pan
                scalePan(title: rightTitle, icon: rightIcon, color: rightColor)
                    .offset(x: 72, y: CGFloat(currentTilt * 1.4))
            }
            .frame(height: 92)

            Image(systemName: "triangle.fill")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(BrandColors.gold.opacity(0.85))
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }

    private func scalePan(title: String, icon: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(color)
            Text(title)
                .font(.system(size: 9.5, weight: .bold, design: .rounded))
                .foregroundStyle(BrandColors.ivory)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(width: 82)
        .background(BrandColors.navyElevated.opacity(0.95))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(color.opacity(0.6), lineWidth: 1.3)
        )
    }
}

/// Branching Y-fork visual with animated decision traveler dot and outcome pills.
public struct ReelBranchForkDiagram: View {
    private let originText: String
    private let upperText: String
    private let upperColor: Color
    private let lowerText: String
    private let lowerColor: Color
    private let progress: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        originText: String,
        upperText: String,
        upperColor: Color? = nil,
        lowerText: String,
        lowerColor: Color? = nil,
        progress: Double = 1.0
    ) {
        self.originText = originText
        self.upperText = upperText
        self.upperColor = upperColor ?? BrandColors.positiveGreen
        self.lowerText = lowerText
        self.lowerColor = lowerColor ?? BrandColors.riskCoral
        self.progress = progress
    }

    public var body: some View {
        let p = reduceMotion ? 1.0 : min(max(progress, 0.0), 1.0)

        ZStack {
            Path { path in
                path.move(to: CGPoint(x: 42, y: 84))
                path.addCurve(
                    to: CGPoint(x: 168, y: 34),
                    control1: CGPoint(x: 96, y: 84),
                    control2: CGPoint(x: 112, y: 34)
                )
            }
            .trim(from: 0, to: 0.35 + 0.65 * p)
            .stroke(upperColor.opacity(0.85), style: StrokeStyle(lineWidth: 3.2, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 42, y: 84))
                path.addCurve(
                    to: CGPoint(x: 168, y: 134),
                    control1: CGPoint(x: 96, y: 84),
                    control2: CGPoint(x: 112, y: 134)
                )
            }
            .trim(from: 0, to: 0.35 + 0.65 * p)
            .stroke(lowerColor.opacity(0.75), style: StrokeStyle(lineWidth: 3.0, lineCap: .round, dash: [6, 4]))

            ReelMetricPill(value: originText, accentColor: BrandColors.gold, isFilled: true)
                .position(x: 44, y: 84)

            ReelMetricPill(value: upperText, systemImage: "arrow.up.right", accentColor: upperColor)
                .position(x: 176, y: 34)

            ReelMetricPill(value: lowerText, systemImage: "arrow.down.right", accentColor: lowerColor)
                .position(x: 176, y: 134)
        }
        .frame(width: 232, height: 168)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

/// Step node descriptor for timeline & sequential verification flows.
public struct ReelStepNode: Identifiable, Sendable, Hashable {
    public let id: String
    public let label: String
    public let icon: String
    public let color: Color

    public init(id: String? = nil, label: String, icon: String, color: Color? = nil) {
        self.id = id ?? label
        self.label = label
        self.icon = icon
        self.color = color ?? BrandColors.gold
    }
}

/// Sequential 2- or 3-node timeline track with progressive beam illumination.
public struct ReelStepTimelineTrack: View {
    private let nodes: [ReelStepNode]
    private let progress: Double
    private let connectorColor: Color

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        nodes: [ReelStepNode],
        progress: Double = 1.0,
        connectorColor: Color? = nil
    ) {
        self.nodes = nodes
        self.progress = progress
        self.connectorColor = connectorColor ?? BrandColors.gold
    }

    public var body: some View {
        let p = reduceMotion ? 1.0 : min(max(progress, 0.0), 1.0)

        ZStack {
            GeometryReader { geo in
                let y = geo.size.height * 0.34
                let startX: CGFloat = 28
                let endX = max(startX + 10, geo.size.width - 28)

                Path { path in
                    path.move(to: CGPoint(x: startX, y: y))
                    path.addLine(to: CGPoint(x: endX, y: y))
                }
                .stroke(Color.white.opacity(0.14), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))

                Path { path in
                    path.move(to: CGPoint(x: startX, y: y))
                    path.addLine(to: CGPoint(x: endX, y: y))
                }
                .trim(from: 0, to: p)
                .stroke(connectorColor, style: StrokeStyle(lineWidth: 3.0, lineCap: .round))
            }

            HStack(spacing: 12) {
                ForEach(Array(nodes.enumerated()), id: \.element.id) { index, node in
                    let threshold = nodes.count > 1 ? Double(index) / Double(nodes.count - 1) * 0.8 : 0
                    let active = reduceMotion || p >= threshold

                    VStack(spacing: 6) {
                        Circle()
                            .fill(active ? node.color.opacity(0.22) : BrandColors.navyElevated)
                            .frame(width: 40, height: 40)
                            .overlay(
                                Circle()
                                    .stroke(active ? node.color : Color.white.opacity(0.2), lineWidth: 1.8)
                            )
                            .overlay(
                                Image(systemName: node.icon)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundStyle(active ? node.color : BrandColors.mistTertiary)
                            )
                            .shadow(color: active ? node.color.opacity(0.4) : .clear, radius: 6)

                        Text(node.label)
                            .font(.system(size: 9.5, weight: .bold, design: .rounded))
                            .foregroundStyle(active ? BrandColors.ivory : BrandColors.mistTertiary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .frame(height: 76)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

// MARK: - Scam Alert Mockup, Scanner & Rule Seal Primitives

/// Crisp dark SMS / UPI / Ad alert card mockup used in safety & scam Reels.
public struct ReelAlertMockupCard: View {
    private let headerLabel: String
    private let senderText: String
    private let headline: String
    private let detailText: String?
    private let badgeText: String?
    private let accentColor: Color
    private let isStruckThrough: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        headerLabel: String,
        senderText: String,
        headline: String,
        detailText: String? = nil,
        badgeText: String? = nil,
        accentColor: Color? = nil,
        isStruckThrough: Bool = false
    ) {
        self.headerLabel = headerLabel
        self.senderText = senderText
        self.headline = headline
        self.detailText = detailText
        self.badgeText = badgeText
        self.accentColor = accentColor ?? BrandColors.riskCoral
        self.isStruckThrough = isStruckThrough
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Circle()
                    .fill(accentColor)
                    .frame(width: 7, height: 7)
                Text(headerLabel)
                    .font(.system(size: 8.5, weight: .heavy, design: .rounded))
                    .tracking(0.8)
                    .foregroundStyle(accentColor)
                Spacer(minLength: 4)
                if let badgeText {
                    Text(badgeText)
                        .font(.system(size: 8.5, weight: .heavy, design: .rounded))
                        .foregroundStyle(BrandColors.navy)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(accentColor)
                        .clipShape(Capsule())
                }
            }

            Text(senderText)
                .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                .foregroundStyle(BrandColors.mistNeutral)
                .lineLimit(1)

            Text(headline)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(BrandColors.ivory)
                .strikethrough(isStruckThrough, color: BrandColors.riskCoral)
                .lineLimit(2)

            if let detailText {
                Text(detailText)
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundStyle(accentColor.opacity(reduceMotion ? 0.95 : 0.95))
                    .lineLimit(1)
            }
        }
        .padding(11)
        .frame(width: 212, alignment: .leading)
        .background(BrandColors.navyElevated.opacity(0.95))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(accentColor.opacity(0.65), lineWidth: 1.4)
        )
        .shadow(color: accentColor.opacity(0.22), radius: 10)
        .accessibilityHidden(true)
    }
}

/// Sharp red-flag inspection tag for highlighting deceptive links, senders, or countdowns.
public struct ReelRedFlagChip: View {
    private let icon: String
    private let text: String
    private let accentColor: Color
    private let isHighlighted: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        icon: String = "flag.fill",
        text: String,
        accentColor: Color? = nil,
        isHighlighted: Bool = true
    ) {
        self.icon = icon
        self.text = text
        self.accentColor = accentColor ?? BrandColors.riskCoral
        self.isHighlighted = isHighlighted
    }

    public var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(accentColor)
            Text(text)
                .font(.system(size: 9.5, weight: .bold, design: .rounded))
                .foregroundStyle(BrandColors.ivory)
                .lineLimit(1)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(accentColor.opacity(isHighlighted ? 0.22 : 0.10))
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(accentColor.opacity(reduceMotion ? 0.7 : (isHighlighted ? 0.85 : 0.3)), lineWidth: 1)
        )
        .accessibilityHidden(true)
    }
}

/// Animated scanner laser beam sweeping across an alert or URL mockup.
public struct ReelScannerBeamOverlay: View {
    private let isVerticalSweep: Bool
    private let beamColor: Color
    private let progress: Double
    private let staticProgress: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        isVerticalSweep: Bool = true,
        beamColor: Color? = nil,
        progress: Double = 0.5,
        staticProgress: Double = 0.55
    ) {
        self.isVerticalSweep = isVerticalSweep
        self.beamColor = beamColor ?? BrandColors.riskCoral
        self.progress = progress
        self.staticProgress = staticProgress
    }

    public var body: some View {
        let p = reduceMotion ? staticProgress : min(max(progress, 0.05), 0.95)

        GeometryReader { geo in
            if isVerticalSweep {
                let y = geo.size.height * CGFloat(p)
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [.clear, beamColor.opacity(0.85), .clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 3)
                    .shadow(color: beamColor, radius: 6)
                    .position(x: geo.size.width * 0.5, y: y)
            } else {
                let x = geo.size.width * CGFloat(p)
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [.clear, beamColor.opacity(0.85), .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 3)
                    .shadow(color: beamColor, radius: 6)
                    .position(x: x, y: geo.size.height * 0.5)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Bold creator stamp overlay (e.g. `"PIN = DEBIT"`, `"TRAP"`, `"SPOOFED"`).
public struct ReelStampOverlay: View {
    private let text: String
    private let accentColor: Color
    private let angleDegrees: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        text: String,
        accentColor: Color? = nil,
        angleDegrees: Double = -8
    ) {
        self.text = text
        self.accentColor = accentColor ?? BrandColors.riskCoral
        self.angleDegrees = angleDegrees
    }

    public var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .black, design: .rounded))
            .tracking(1.1)
            .foregroundStyle(accentColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(BrandColors.navy.opacity(0.92))
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(accentColor, lineWidth: 1.8)
            )
            .rotationEffect(.degrees(reduceMotion ? angleDegrees : angleDegrees))
            .shadow(color: accentColor.opacity(0.45), radius: 8)
            .accessibilityHidden(true)
    }
}

/// High-craft Scene 3 Rule seal/shield badge with optional Reduce-Motion-safe orbit ring.
public struct ReelVerificationShieldBadge: View {
    private let icon: String
    private let title: String
    private let subtitle: String?
    private let accentColor: Color
    private let showOrbitRing: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        icon: String,
        title: String,
        subtitle: String? = nil,
        accentColor: Color? = nil,
        showOrbitRing: Bool = true
    ) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.accentColor = accentColor ?? BrandColors.positiveGreen
        self.showOrbitRing = showOrbitRing
    }

    public var body: some View {
        ReelPulsePhaseView(speed: 0.25, staticPhase: 0.5, isPingPong: false) { phase in
            ZStack {
                if showOrbitRing {
                    Circle()
                        .stroke(accentColor.opacity(0.35), style: StrokeStyle(lineWidth: 2, dash: [7, 6]))
                        .frame(width: 152, height: 152)
                        .rotationEffect(.degrees(reduceMotion ? 0 : phase * 360))
                }

                VStack(spacing: 6) {
                    ZStack {
                        Circle()
                            .fill(accentColor.opacity(0.18))
                            .frame(width: 68, height: 68)
                            .overlay(
                                Circle()
                                    .stroke(accentColor.opacity(0.75), lineWidth: 1.8)
                            )
                        Image(systemName: icon)
                            .font(.system(size: 30, weight: .bold))
                            .foregroundStyle(accentColor)
                    }

                    Text(title)
                        .font(.system(size: 11.5, weight: .heavy, design: .rounded))
                        .tracking(0.6)
                        .foregroundStyle(BrandColors.ivory)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)

                    if let subtitle {
                        Text(subtitle)
                            .font(.system(size: 9.5, weight: .bold, design: .rounded))
                            .foregroundStyle(accentColor)
                            .lineLimit(1)
                    }
                }
                .padding(.horizontal, 12)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Pulsing helpline or trusted-channel beacon (`1930`, `OFFICIAL APP`, `HTTPS`).
public struct ReelHelplineBeacon: View {
    private let codeText: String
    private let subtitle: String?
    private let icon: String
    private let accentColor: Color

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        codeText: String,
        subtitle: String? = nil,
        icon: String = "phone.badge.checkmark.fill",
        accentColor: Color? = nil
    ) {
        self.codeText = codeText
        self.subtitle = subtitle
        self.icon = icon
        self.accentColor = accentColor ?? BrandColors.positiveGreen
    }

    public var body: some View {
        ReelPulsePhaseView(speed: 0.45, staticPhase: 0.55, isPingPong: false) { phase in
            ZStack {
                ForEach(0..<2, id: \.self) { idx in
                    let ringPhase = reduceMotion
                        ? (0.35 + Double(idx) * 0.35)
                        : (phase + Double(idx) * 0.5).truncatingRemainder(dividingBy: 1.0)
                    Circle()
                        .stroke(accentColor.opacity((1.0 - ringPhase) * 0.45), lineWidth: 1.6)
                        .frame(width: 64 + CGFloat(ringPhase) * 44, height: 64 + CGFloat(ringPhase) * 44)
                }

                HStack(spacing: 6) {
                    Image(systemName: icon)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(BrandColors.navy)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(codeText)
                            .font(.system(size: 12, weight: .black, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(BrandColors.navy)
                        if let subtitle {
                            Text(subtitle)
                                .font(.system(size: 8, weight: .bold, design: .rounded))
                                .foregroundStyle(BrandColors.navy.opacity(0.8))
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(accentColor)
                .clipShape(Capsule())
                .shadow(color: accentColor.opacity(0.45), radius: 8)
            }
        }
        .accessibilityHidden(true)
    }
}

import SwiftUI

// MARK: - 1. Compound Interest Rising Bars + Curve (`lesson.compound_interest`)

struct CompoundBarsVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let bars: [ReelBarDatum] = [
        ReelBarDatum(label: "Y1", fraction: 0.24, valueText: "11K", color: BrandColors.positiveGreen),
        ReelBarDatum(label: "Y2", fraction: 0.34, valueText: "12.1K", color: BrandColors.positiveGreen),
        ReelBarDatum(label: "Y3", fraction: 0.48, valueText: "13.3K", color: BrandColors.positiveGreen),
        ReelBarDatum(label: "Y4", fraction: 0.68, valueText: "14.6K", color: BrandColors.positiveGreen),
        ReelBarDatum(label: "Y5", fraction: 0.94, valueText: "16.1K", capText: "1.6x", color: BrandColors.gold, isHighlighted: true)
    ]

    private static let curvePoints: [CGPoint] = [
        CGPoint(x: 0.06, y: 0.14),
        CGPoint(x: 0.28, y: 0.26),
        CGPoint(x: 0.52, y: 0.44),
        CGPoint(x: 0.76, y: 0.68),
        CGPoint(x: 0.95, y: 0.96)
    ]

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.36, staticPhase: 1.0, isPingPong: true) { phase in
                let activePhase = reduceMotion ? 1.0 : phase
                ZStack {
                    ReelGridBackdrop(columns: 4, rows: 3, accentColor: BrandColors.positiveGreen)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 14)

                    VStack(spacing: 8) {
                        HStack {
                            ReelMetricPill(
                                title: "COMPOUND",
                                value: "+\(Int((61 * activePhase).rounded()))%",
                                systemImage: "chart.line.uptrend.xyaxis",
                                accentColor: BrandColors.gold
                            )
                            Spacer()
                            ReelAnimatedCounterLabel(
                                fromValue: 10_000,
                                toValue: 16_105,
                                progress: activePhase,
                                accentColor: BrandColors.positiveGreen
                            )
                        }

                        ZStack(alignment: .bottom) {
                            ReelAnimatedBarChart(
                                bars: Self.bars,
                                progress: activePhase,
                                barWidth: 26,
                                maxBarHeight: 96,
                                spacing: 11
                            )

                            curveOverlay(progress: activePhase)
                                .frame(width: 204, height: 108)
                                .offset(y: -16)
                        }
                    }
                    .padding(10)
                }
            }
        }
    }

    private func curveOverlay(progress: Double) -> some View {
        let trimEnd = reduceMotion ? 1.0 : (0.25 + 0.75 * progress)
        return GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            Path { path in
                let mapped = Self.curvePoints.map { CGPoint(x: $0.x * w, y: (1.0 - $0.y) * h) }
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
            .trim(from: 0, to: trimEnd)
            .stroke(BrandColors.gold, style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
            .shadow(color: BrandColors.gold.opacity(0.6), radius: 6)
        }
    }
}

// MARK: - 2. Inflation Nominal vs Real Wave (`lesson.inflation_purchasing_power`)

struct InflationWaveVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let nominalPoints: [CGPoint] = [
        CGPoint(x: 0.04, y: 0.42),
        CGPoint(x: 0.30, y: 0.52),
        CGPoint(x: 0.58, y: 0.66),
        CGPoint(x: 0.96, y: 0.84)
    ]

    private static let realPoints: [CGPoint] = [
        CGPoint(x: 0.04, y: 0.42),
        CGPoint(x: 0.30, y: 0.34),
        CGPoint(x: 0.58, y: 0.25),
        CGPoint(x: 0.96, y: 0.14)
    ]

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.34, staticPhase: 1.0, isPingPong: true) { phase in
                let p = reduceMotion ? 1.0 : phase
                VStack(spacing: 8) {
                    HStack(spacing: 6) {
                        ReelMetricPill(value: "NOMINAL ↑", accentColor: BrandColors.gold)
                        Spacer()
                        ReelMetricPill(value: "REAL ↓", systemImage: "arrow.down.right", accentColor: BrandColors.riskCoral)
                    }

                    ZStack {
                        ReelDualCurveChart(
                            primaryPoints: Self.nominalPoints,
                            secondaryPoints: Self.realPoints,
                            primaryColor: BrandColors.gold,
                            secondaryColor: BrandColors.riskCoral,
                            secondaryDashed: true,
                            fillDivergence: true,
                            progress: p
                        )

                        VStack(spacing: 2) {
                            Text("GAP")
                                .font(.system(size: 8.5, weight: .black, design: .rounded))
                                .tracking(1.0)
                                .foregroundStyle(BrandColors.ivory.opacity(0.75))
                            Text("6% CPI")
                                .font(.system(size: 11, weight: .heavy, design: .rounded))
                                .monospacedDigit()
                                .foregroundStyle(BrandColors.riskCoral)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(BrandColors.navy.opacity(0.86))
                        .clipShape(Capsule())
                        .offset(x: 42, y: 2)
                    }
                    .frame(height: 126)

                    HStack {
                        Text("Y0")
                        Spacer()
                        Text("REAL VALUE EROSION")
                            .foregroundStyle(BrandColors.riskCoral)
                        Spacer()
                        Text("Y5")
                    }
                    .font(.system(size: 8.5, weight: .bold, design: .rounded))
                    .foregroundStyle(BrandColors.mistNeutral)
                }
                .padding(10)
            }
        }
    }
}

// MARK: - 3. Liquidity Speed Lanes (`concept.liquidity`)

struct LiquiditySpeedLanesVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.42, staticPhase: 0.95, isPingPong: true) { phase in
                let p = reduceMotion ? 1.0 : phase
                let lanes: [ReelBarDatum] = [
                    ReelBarDatum(
                        label: "Cash in Hand",
                        fraction: 0.96,
                        valueText: "INSTANT",
                        color: BrandColors.positiveGreen,
                        isHighlighted: true
                    ),
                    ReelBarDatum(
                        label: "Savings Reserve",
                        fraction: 0.72,
                        valueText: "FAST",
                        color: BrandColors.gold
                    ),
                    ReelBarDatum(
                        label: "Locked Asset",
                        fraction: 0.28,
                        valueText: "SLOW",
                        color: BrandColors.riskCoral,
                        isLocked: true
                    )
                ]

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        ReelMetricPill(
                            title: "SPEED",
                            value: "TO CASH",
                            systemImage: "bolt.fill",
                            accentColor: BrandColors.positiveGreen
                        )
                        Spacer()
                        Text("LIQUIDITY")
                            .font(.system(size: 9, weight: .black, design: .rounded))
                            .tracking(1.1)
                            .foregroundStyle(BrandColors.gold)
                    }

                    ReelHorizontalLaneGroup(lanes: lanes, progress: p, barHeight: 13)
                        .padding(10)
                        .background(BrandColors.navyElevated.opacity(0.9))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(BrandColors.positiveGreen.opacity(0.35), lineWidth: 1)
                        )
                }
                .padding(8)
            }
        }
    }
}

// MARK: - 4. Time Value Orbital Clock + Curve (`concept.time_value`)

struct TimeValueClockCurveVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let growthCurve: [CGPoint] = [
        CGPoint(x: 0.05, y: 0.14),
        CGPoint(x: 0.35, y: 0.28),
        CGPoint(x: 0.65, y: 0.56),
        CGPoint(x: 0.95, y: 0.94)
    ]

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.28, staticPhase: 0.88, isPingPong: false) { phase in
                let p = reduceMotion ? 0.88 : phase
                let multiplier = 1.0 + 2.2 * p

                VStack(spacing: 10) {
                    HStack(spacing: 12) {
                        // Orbital clock dial
                        ZStack {
                            Circle()
                                .stroke(BrandColors.gold.opacity(0.25), lineWidth: 3)
                                .frame(width: 66, height: 66)

                            Circle()
                                .trim(from: 0, to: max(0.15, p))
                                .stroke(BrandColors.gold, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                                .frame(width: 66, height: 66)
                                .rotationEffect(.degrees(-90))

                            Rectangle()
                                .fill(BrandColors.ivory)
                                .frame(width: 2.5, height: 22)
                                .offset(y: -11)
                                .rotationEffect(.degrees(p * 360.0))

                            Circle()
                                .fill(BrandColors.gold)
                                .frame(width: 8, height: 8)
                        }

                        VStack(alignment: .leading, spacing: 5) {
                            ReelMetricPill(
                                title: "TIME",
                                value: "₹1 → ₹\(ReelMotionMath.formatNumber(multiplier, decimals: 1))",
                                systemImage: "clock.arrow.circlepath",
                                accentColor: BrandColors.gold
                            )
                            Text("EARLIER = MORE PERIODS")
                                .font(.system(size: 8.5, weight: .bold, design: .rounded))
                                .foregroundStyle(BrandColors.mistNeutral)
                        }
                    }

                    ReelDualCurveChart(
                        primaryPoints: Self.growthCurve,
                        secondaryPoints: [
                            CGPoint(x: 0.05, y: 0.14),
                            CGPoint(x: 0.95, y: 0.42)
                        ],
                        primaryColor: BrandColors.positiveGreen,
                        secondaryColor: BrandColors.mistTertiary,
                        secondaryDashed: true,
                        fillDivergence: true,
                        progress: reduceMotion ? 1.0 : p
                    )
                    .frame(height: 102)
                }
                .padding(10)
            }
        }
    }
}

// MARK: - 5. Compound Snowball Concentric Rings (`concept.compound_interest`)

struct CompoundSnowballRingsVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.35, staticPhase: 0.9, isPingPong: true) { phase in
                let p = reduceMotion ? 1.0 : (0.55 + 0.45 * phase)

                VStack(spacing: 8) {
                    ZStack {
                        ForEach(0..<3, id: \.self) { ring in
                            let base = CGFloat(56 + ring * 34)
                            let scaled = base * CGFloat(0.92 + 0.08 * p)
                            Circle()
                                .fill(
                                    ring == 0
                                        ? BrandColors.gold.opacity(0.24)
                                        : BrandColors.positiveGreen.opacity(0.10)
                                )
                                .frame(width: scaled, height: scaled)
                                .overlay(
                                    Circle()
                                        .stroke(
                                            ring == 0 ? BrandColors.gold : BrandColors.positiveGreen.opacity(0.75 - Double(ring) * 0.2),
                                            style: ring == 2 ? StrokeStyle(lineWidth: 2, dash: [6, 4]) : StrokeStyle(lineWidth: 2)
                                        )
                                )
                        }

                        VStack(spacing: 2) {
                            Text("P + I")
                                .font(.system(size: 13, weight: .black, design: .rounded))
                                .foregroundStyle(BrandColors.gold)
                            Text("SNOWBALL")
                                .font(.system(size: 8, weight: .bold, design: .rounded))
                                .foregroundStyle(BrandColors.ivory)
                        }
                    }
                    .frame(height: 142)

                    HStack(spacing: 8) {
                        ReelMetricPill(value: "SAVINGS ↑", systemImage: "arrow.up.right", accentColor: BrandColors.positiveGreen)
                        ReelMetricPill(value: "DEBT ↑", systemImage: "exclamationmark.triangle.fill", accentColor: BrandColors.riskCoral)
                    }
                }
                .padding(8)
            }
        }
    }
}

// MARK: - 6. Inflation Price Escalator (`concept.inflation`)

struct InflationPriceEscalatorVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let priceBars: [ReelBarDatum] = [
        ReelBarDatum(label: "Y0", fraction: 0.45, valueText: "10K", color: BrandColors.gold),
        ReelBarDatum(label: "Y1", fraction: 0.54, valueText: "10.6K", color: BrandColors.gold),
        ReelBarDatum(label: "Y2", fraction: 0.63, valueText: "11.2K", color: BrandColors.riskCoral),
        ReelBarDatum(label: "Y3", fraction: 0.74, valueText: "11.9K", color: BrandColors.riskCoral),
        ReelBarDatum(label: "Y5", fraction: 0.96, valueText: "13.4K", capText: "+34%", color: BrandColors.riskCoral, isHighlighted: true)
    ]

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.34, staticPhase: 1.0, isPingPong: true) { phase in
                let p = reduceMotion ? 1.0 : phase
                VStack(spacing: 8) {
                    HStack {
                        ReelMetricPill(
                            title: "CPI",
                            value: "6%/YR",
                            systemImage: "cart.fill",
                            accentColor: BrandColors.riskCoral
                        )
                        Spacer()
                        ReelAnimatedCounterLabel(
                            fromValue: 10_000,
                            toValue: 13_382,
                            progress: p,
                            accentColor: BrandColors.riskCoral,
                            caption: "BASKET COST"
                        )
                    }

                    ReelAnimatedBarChart(
                        bars: Self.priceBars,
                        progress: p,
                        barWidth: 26,
                        maxBarHeight: 96,
                        spacing: 10
                    )
                }
                .padding(10)
            }
        }
    }
}

// MARK: - 7. Purchasing Power Shrinking Grid (`concept.purchasing_power`)

struct PurchasingPowerShrinkVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.35, staticPhase: 1.0, isPingPong: true) { phase in
                let p = reduceMotion ? 1.0 : phase
                let fadedOut = p > 0.45

                VStack(spacing: 12) {
                    HStack {
                        ReelMetricPill(
                            title: "FACE VALUE",
                            value: "₹10,000",
                            systemImage: "banknote.fill",
                            accentColor: BrandColors.gold,
                            isFilled: true
                        )
                        Spacer()
                        Text("75% BUYING")
                            .font(.system(size: 10, weight: .black, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(BrandColors.riskCoral)
                    }

                    // 2x2 basket item grid where the 4th item shrinks/ghosts out
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        basketCell(icon: "cart.fill", label: "Groceries", active: true)
                        basketCell(icon: "bolt.fill", label: "Utilities", active: true)
                        basketCell(icon: "tram.fill", label: "Transit", active: true)
                        basketCell(icon: "bag.fill", label: "Lost Item", active: !fadedOut)
                    }
                    .padding(10)
                    .background(BrandColors.navyElevated.opacity(0.88))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(BrandColors.riskCoral.opacity(0.4), lineWidth: 1)
                    )

                    Text("SAME NOTE · FEWER GOODS (≈ ₹7,473)")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .foregroundStyle(BrandColors.mistNeutral)
                }
                .padding(8)
            }
        }
    }

    private func basketCell(icon: String, label: String, active: Bool) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(active ? BrandColors.positiveGreen : BrandColors.riskCoral.opacity(0.5))
            Text(label)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(active ? BrandColors.ivory : BrandColors.mistTertiary)
                .strikethrough(!active, color: BrandColors.riskCoral)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 9)
        .background(active ? BrandColors.positiveGreen.opacity(0.14) : BrandColors.riskCoral.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .stroke(
                    active ? BrandColors.positiveGreen.opacity(0.5) : BrandColors.riskCoral.opacity(0.45),
                    style: active ? StrokeStyle(lineWidth: 1) : StrokeStyle(lineWidth: 1, dash: [4, 3])
                )
        )
        .scaleEffect(active ? 1.0 : 0.92)
        .opacity(active ? 1.0 : 0.55)
    }
}

// MARK: - 8. Real Return Waterfall Bridge (`concept.real_return`)

struct RealReturnBridgeVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.36, staticPhase: 1.0, isPingPong: true) { phase in
                let p = reduceMotion ? 1.0 : (0.35 + 0.65 * phase)

                VStack(spacing: 10) {
                    HStack {
                        ReelMetricPill(value: "+4% NOMINAL", accentColor: BrandColors.positiveGreen)
                        Spacer()
                        ReelMetricPill(value: "-6% CPI", accentColor: BrandColors.riskCoral)
                    }

                    // Zero-baseline bridge chart
                    ZStack {
                        ReelGridBackdrop(
                            columns: 3,
                            rows: 4,
                            thresholdFraction: 0.5,
                            thresholdLabel: "0% BASE",
                            thresholdColor: BrandColors.gold
                        )

                        HStack(spacing: 18) {
                            bridgeBar(label: "Nominal", value: "+4%", height: 42 * p, isPositive: true, color: BrandColors.positiveGreen)
                            bridgeBar(label: "Inflation", value: "-6%", height: 64 * p, isPositive: false, color: BrandColors.riskCoral)
                            bridgeBar(label: "Real", value: "-2%", height: 28 * p, isPositive: false, color: BrandColors.gold)
                        }
                    }
                    .frame(height: 124)

                    Text("REAL RETURN = (1+r)/(1+i) − 1")
                        .font(.system(size: 9, weight: .heavy, design: .monospaced))
                        .foregroundStyle(BrandColors.mistNeutral)
                }
                .padding(10)
            }
        }
    }

    private func bridgeBar(label: String, value: String, height: CGFloat, isPositive: Bool, color: Color) -> some View {
        VStack(spacing: 3) {
            if isPositive {
                Spacer(minLength: 0)
                Text(value)
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(color)
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(color)
                    .frame(width: 34, height: max(10, height))
                Color.clear.frame(height: 56)
            } else {
                Color.clear.frame(height: 56)
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(color)
                    .frame(width: 34, height: max(10, height))
                Text(value)
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(color)
                Spacer(minLength: 0)
            }
            Text(label)
                .font(.system(size: 9, weight: .bold, design: .rounded))
                .foregroundStyle(BrandColors.ivory)
        }
        .frame(width: 48, height: 118)
    }
}

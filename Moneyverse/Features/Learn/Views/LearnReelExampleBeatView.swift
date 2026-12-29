import SwiftUI

/// Scene 2 (Example) visual beat renderer for all 24 LEARN Reels.
/// Renders topic-matched Finance-Creator visual stories inside Zone 2 (`248 × 224`)
/// while honoring `accessibilityReduceMotion` and LTR directional invariance.
public struct LearnReelExampleBeatView: View {
    private let kind: ReelExampleBeatKind

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(itemID: String, world: WorldIdentifier? = nil) {
        _ = world
        self.kind = ReelExampleBeatKind.resolve(id: itemID)
    }

    public init(kind: ReelExampleBeatKind) {
        self.kind = kind
    }

    public var body: some View {
        ReelStageCanvas(width: 248, height: 224, forceLTR: true) {
            Group {
                switch kind {
                // Lessons (7)
                case .phishingSmsExample:
                    PhishingSmsExampleView()
                case .upiCollectTrapExample:
                    UpiCollectTrapExampleView()
                case .savedContactCheckExample:
                    SavedContactCheckExampleView()
                case .compoundVsSimpleExample:
                    CompoundVsSimpleExampleView()
                case .inflationRateGapExample:
                    InflationRateGapExampleView()
                case .fifteenHundredSplitExample:
                    FifteenHundredSplitExampleView()
                case .crossWorldRippleExample:
                    CrossWorldRippleExampleView()

                // Financial Concepts (14)
                case .accessoryBufferDrainExample:
                    AccessoryBufferDrainExampleView()
                case .urgentRepairCashExample:
                    UrgentRepairCashExampleView()
                case .earlyVsLateStartExample:
                    EarlyVsLateStartExampleView()
                case .tenKStepStackExample:
                    TenKStepStackExampleView()
                case .basketPriceFlipExample:
                    BasketPriceFlipExampleView()
                case .nominalVsRealBarExample:
                    NominalVsRealBarExampleView()
                case .fourVsSixTugExample:
                    FourVsSixTugExampleView()
                case .assetShiftSteadyExample:
                    AssetShiftSteadyExampleView()
                case .lookalikeUrlSmsExample:
                    LookalikeUrlSmsExampleView()
                case .newNumberColleagueExample:
                    NewNumberColleagueExampleView()
                case .thirtyMinCountdownExample:
                    ThirtyMinCountdownExampleView()
                case .cashbackCollectCardExample:
                    CashbackCollectCardExampleView()
                case .unlockFeeLossExample:
                    UnlockFeeLossExampleView()
                case .cancelDebitOtpExample:
                    CancelDebitOtpExampleView()

                // Scam Alerts (3)
                case .kycThreeFlagScanExample:
                    KycThreeFlagScanExampleView()
                case .noPriorOrderCheckExample:
                    NoPriorOrderCheckExampleView()
                case .escalatingFeeLadderExample:
                    EscalatingFeeLadderExampleView()
                }
            }
            .opacity(reduceMotion ? 1.0 : 1.0)
        }
    }
}

// MARK: - Lessons (1–7)

private struct PhishingSmsExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.42, staticPhase: 0.65, isPingPong: true) { phase in
            let p = reduceMotion ? 0.65 : phase
            VStack(spacing: 10) {
                ZStack {
                    ReelAlertMockupCard(
                        headerLabel: "SMS ALERT",
                        senderText: "+91-98XXX-1029",
                        headline: "Account BLOCKED in 2H",
                        detailText: "http://kyc-verify-now.co",
                        badgeText: "URGENT",
                        accentColor: BrandColors.riskCoral
                    )
                    ReelScannerBeamOverlay(
                        isVerticalSweep: true,
                        beamColor: BrandColors.riskCoral,
                        progress: p,
                        staticProgress: 0.62
                    )
                    .frame(width: 212, height: 96)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                HStack(spacing: 8) {
                    ReelRedFlagChip(
                        icon: "clock.badge.exclamationmark",
                        text: "2H FEAR",
                        accentColor: BrandColors.riskCoral,
                        isHighlighted: reduceMotion || p < 0.55
                    )
                    ReelRedFlagChip(
                        icon: "link.badge.plus",
                        text: "FAKE LINK",
                        accentColor: BrandColors.gold,
                        isHighlighted: reduceMotion || p >= 0.45
                    )
                }
            }
        }
        .accessibilityHidden(true)
    }
}

private struct UpiCollectTrapExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.34, staticPhase: 0.85, isPingPong: true) { phase in
            let showTrap = reduceMotion || phase >= 0.45
            VStack(spacing: 10) {
                ZStack {
                    ReelAlertMockupCard(
                        headerLabel: showTrap ? "OUTGOING DEBIT" : "UPI COLLECT",
                        senderText: "cashback-claim@upi",
                        headline: showTrap ? "-₹2,400 DEBITED" : "₹2,400 Cashback",
                        detailText: showTrap ? "PIN AUTHORISED SEND" : "Tap & Enter PIN ->",
                        badgeText: showTrap ? "TRAP" : "PROMO",
                        accentColor: showTrap ? BrandColors.riskCoral : BrandColors.gold
                    )

                    if showTrap {
                        ReelStampOverlay(
                            text: "PIN = SEND",
                            accentColor: BrandColors.riskCoral,
                            angleDegrees: -7
                        )
                        .offset(x: 42, y: 26)
                    }
                }

                ReelMetricPill(
                    title: "RULE",
                    value: "NO PIN TO RECEIVE",
                    systemImage: "exclamationmark.triangle.fill",
                    accentColor: BrandColors.gold
                )
            }
        }
        .accessibilityHidden(true)
    }
}

private struct SavedContactCheckExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.5, staticPhase: 0.75, isPingPong: true) { phase in
            let p = reduceMotion ? 0.75 : phase
            VStack(spacing: 10) {
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 4) {
                            Image(systemName: "questionmark.bubble.fill")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(BrandColors.riskCoral)
                            Text("NEW # TEXT")
                                .font(.system(size: 9, weight: .heavy, design: .rounded))
                                .foregroundStyle(BrandColors.riskCoral)
                        }
                        Text("+91-88XXX")
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .foregroundStyle(BrandColors.mistNeutral)
                        Text("Need ₹1,500")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundStyle(BrandColors.ivory)
                    }
                    .padding(10)
                    .frame(width: 104, alignment: .leading)
                    .background(BrandColors.navyElevated.opacity(0.92))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(BrandColors.riskCoral.opacity(0.65), lineWidth: 1.2)
                    )

                    Image(systemName: "arrow.left.arrow.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(BrandColors.gold)

                    VStack(alignment: .leading, spacing: 5) {
                        HStack(spacing: 4) {
                            Image(systemName: "phone.fill")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(BrandColors.positiveGreen)
                            Text("SAVED #")
                                .font(.system(size: 9, weight: .heavy, design: .rounded))
                                .foregroundStyle(BrandColors.positiveGreen)
                        }
                        HStack(spacing: 3) {
                            ForEach(0..<5, id: \.self) { idx in
                                let wave = 0.4 + 0.6 * abs(sin(p * .pi * 2.0 + Double(idx) * 0.8))
                                Capsule()
                                    .fill(BrandColors.positiveGreen)
                                    .frame(width: 4, height: reduceMotion ? CGFloat(10 + (idx % 3) * 5) : CGFloat(6 + wave * 14))
                            }
                        }
                        .frame(height: 22)
                        Text("Real Check")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundStyle(BrandColors.ivory)
                    }
                    .padding(10)
                    .frame(width: 104, alignment: .leading)
                    .background(BrandColors.navyElevated.opacity(0.92))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(BrandColors.positiveGreen.opacity(0.75), lineWidth: 1.4)
                    )
                }

                ReelMetricPill(
                    title: "VERIFY",
                    value: "CALL SAVED NUMBER",
                    systemImage: "checkmark.shield.fill",
                    accentColor: BrandColors.positiveGreen
                )
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct CompoundVsSimpleExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.36, staticPhase: 1.0, isPingPong: true) { phase in
            let p = reduceMotion ? 1.0 : phase
            VStack(spacing: 8) {
                ReelMetricPill(
                    title: "₹10K @ 10%",
                    value: "YEAR 2 RACE",
                    accentColor: BrandColors.gold
                )

                ReelAnimatedBarChart(
                    bars: [
                        ReelBarDatum(
                            label: "Base",
                            fraction: 0.56,
                            valueText: "₹10,000",
                            color: BrandColors.informationalBlue
                        ),
                        ReelBarDatum(
                            label: "Simple",
                            fraction: 0.78,
                            valueText: "₹12,000",
                            color: BrandColors.mistNeutral
                        ),
                        ReelBarDatum(
                            label: "Compound",
                            fraction: 0.94,
                            valueText: "₹12,100",
                            capText: "+₹100",
                            color: BrandColors.positiveGreen,
                            isHighlighted: true
                        )
                    ],
                    progress: p,
                    barWidth: 36,
                    maxBarHeight: 92,
                    spacing: 18
                )

                Text("INTEREST ON INTEREST")
                    .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                    .tracking(0.8)
                    .foregroundStyle(BrandColors.positiveGreen)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct InflationRateGapExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.38, staticPhase: 0.9, isPingPong: true) { phase in
            let p = reduceMotion ? 0.9 : phase
            VStack(spacing: 10) {
                HStack(spacing: 12) {
                    ReelMetricPill(
                        title: "RETURN",
                        value: "+4%",
                        systemImage: "arrow.up.right",
                        accentColor: BrandColors.gold
                    )
                    ReelMetricPill(
                        title: "CPI",
                        value: "6%",
                        systemImage: "flame.fill",
                        accentColor: BrandColors.riskCoral
                    )
                }

                ReelDualCurveChart(
                    primaryPoints: [
                        CGPoint(x: 0.05, y: 0.25),
                        CGPoint(x: 0.38, y: 0.42),
                        CGPoint(x: 0.72, y: 0.58),
                        CGPoint(x: 0.95, y: 0.70)
                    ],
                    secondaryPoints: [
                        CGPoint(x: 0.05, y: 0.25),
                        CGPoint(x: 0.38, y: 0.20),
                        CGPoint(x: 0.72, y: 0.14),
                        CGPoint(x: 0.95, y: 0.09)
                    ],
                    primaryColor: BrandColors.gold,
                    secondaryColor: BrandColors.riskCoral,
                    secondaryDashed: true,
                    fillDivergence: true,
                    progress: p
                )
                .frame(width: 210, height: 76)

                ReelAnimatedCounterLabel(
                    prefix: "",
                    fromValue: 0,
                    toValue: -2,
                    suffix: "% REAL/YR",
                    decimals: 0,
                    progress: p,
                    accentColor: BrandColors.riskCoral,
                    caption: "LOSES PURCHASING POWER"
                )
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct FifteenHundredSplitExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.35, staticPhase: 0.8, isPingPong: true) { phase in
            let tilt = reduceMotion ? 4.0 : (phase * 6.0 - 1.0)
            VStack(spacing: 10) {
                ReelMetricPill(
                    title: "CHOICE",
                    value: "₹1,500 TODAY",
                    accentColor: BrandColors.gold,
                    isFilled: true
                )

                HStack(spacing: 10) {
                    VStack(spacing: 4) {
                        Image(systemName: "bag.fill")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(BrandColors.riskCoral)
                        Text("SPEND NOW")
                            .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                            .foregroundStyle(BrandColors.ivory)
                        Text("-> ₹0 LATER")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(BrandColors.riskCoral)
                    }
                    .padding(10)
                    .frame(width: 102, height: 84)
                    .background(BrandColors.navyElevated.opacity(0.95))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(BrandColors.riskCoral.opacity(0.65), lineWidth: 1.3)
                    )
                    .rotationEffect(.degrees(-tilt))

                    VStack(spacing: 4) {
                        Image(systemName: "shield.lefthalf.filled")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(BrandColors.positiveGreen)
                        Text("BUFFER")
                            .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                            .foregroundStyle(BrandColors.ivory)
                        Text("-> +GROWTH")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(BrandColors.positiveGreen)
                    }
                    .padding(10)
                    .frame(width: 102, height: 84)
                    .background(BrandColors.navyElevated.opacity(0.95))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(BrandColors.positiveGreen.opacity(0.75), lineWidth: 1.4)
                    )
                    .rotationEffect(.degrees(tilt))
                }

                Text("ONE RUPEE · TWO FUTURES")
                    .font(.system(size: 9, weight: .heavy, design: .rounded))
                    .tracking(0.8)
                    .foregroundStyle(BrandColors.mistNeutral)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct CrossWorldRippleExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.35, staticPhase: 0.9, isPingPong: false) { phase in
            let p = reduceMotion ? 0.9 : phase
            VStack(spacing: 12) {
                ReelMetricPill(
                    title: "CROSS-WORLD",
                    value: "SURVIVE -> GROW",
                    systemImage: "waveform.path.ecg",
                    accentColor: BrandColors.gold
                )

                ReelStepTimelineTrack(
                    nodes: [
                        ReelStepNode(label: "Overspend", icon: "cart.fill", color: BrandColors.riskCoral),
                        ReelStepNode(label: "Thin Buffer", icon: "shield.slash.fill", color: BrandColors.gold),
                        ReelStepNode(label: "Slower GROW", icon: "chart.line.downtrend.xyaxis", color: BrandColors.riskCoral)
                    ],
                    progress: p,
                    connectorColor: BrandColors.riskCoral
                )
                .frame(width: 224)

                ReelRedFlagChip(
                    icon: "clock.arrow.circlepath",
                    text: "DELAYED PRESSURE ACROSS WORLDS",
                    accentColor: BrandColors.gold,
                    isHighlighted: true
                )
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

// MARK: - Financial Concepts (8–21)

private struct AccessoryBufferDrainExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.38, staticPhase: 0.85, isPingPong: true) { phase in
            let p = reduceMotion ? 0.85 : phase
            let remaining = 5000.0 - 1500.0 * p

            VStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text("EMERGENCY BUFFER")
                            .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                            .foregroundStyle(BrandColors.positiveGreen)
                        Spacer()
                        Text("₹\(Int(remaining.rounded()))")
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(BrandColors.ivory)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.white.opacity(0.10))
                            Capsule()
                                .fill(BrandColors.positiveGreen)
                                .frame(width: max(20, geo.size.width * CGFloat(remaining / 5000.0)))
                        }
                    }
                    .frame(height: 12)
                }
                .padding(10)
                .frame(width: 214)
                .background(BrandColors.navyElevated.opacity(0.92))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                HStack(spacing: 6) {
                    Image(systemName: "arrow.down.circle.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(BrandColors.riskCoral)
                    Text("-₹1,500 OPPORTUNITY COST")
                        .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                        .foregroundStyle(BrandColors.riskCoral)
                }

                ReelMetricPill(
                    title: "CART",
                    value: "ACCESSORY ₹1,500",
                    systemImage: "bag.fill",
                    accentColor: BrandColors.riskCoral
                )
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct UrgentRepairCashExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.4, staticPhase: 0.9, isPingPong: true) { phase in
            let p = reduceMotion ? 0.9 : phase
            VStack(spacing: 12) {
                ReelRedFlagChip(
                    icon: "wrench.and.screwdriver.fill",
                    text: "URGENT REPAIR: ₹1,500",
                    accentColor: BrandColors.gold,
                    isHighlighted: true
                )

                ReelHorizontalLaneGroup(
                    lanes: [
                        ReelBarDatum(
                            label: "Cash in Hand",
                            fraction: 0.96,
                            valueText: "INSTANT",
                            color: BrandColors.positiveGreen
                        ),
                        ReelBarDatum(
                            label: "Locked Asset",
                            fraction: 0.30,
                            valueText: "SLOW",
                            color: BrandColors.riskCoral,
                            isLocked: true
                        )
                    ],
                    progress: p,
                    barHeight: 13
                )
                .frame(width: 214)

                ReelMetricPill(
                    title: "LIQUIDITY",
                    value: "READY NOW",
                    systemImage: "bolt.fill",
                    accentColor: BrandColors.positiveGreen
                )
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct EarlyVsLateStartExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.34, staticPhase: 1.0, isPingPong: true) { phase in
            let p = reduceMotion ? 1.0 : phase
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    ReelMetricPill(value: "START Y1", accentColor: BrandColors.positiveGreen)
                    ReelMetricPill(value: "START Y5", accentColor: BrandColors.riskCoral)
                }

                ReelDualCurveChart(
                    primaryPoints: [
                        CGPoint(x: 0.04, y: 0.08),
                        CGPoint(x: 0.32, y: 0.24),
                        CGPoint(x: 0.65, y: 0.54),
                        CGPoint(x: 0.96, y: 0.92)
                    ],
                    secondaryPoints: [
                        CGPoint(x: 0.04, y: 0.08),
                        CGPoint(x: 0.38, y: 0.08),
                        CGPoint(x: 0.68, y: 0.24),
                        CGPoint(x: 0.96, y: 0.48)
                    ],
                    primaryColor: BrandColors.positiveGreen,
                    secondaryColor: BrandColors.riskCoral,
                    secondaryDashed: true,
                    fillDivergence: true,
                    progress: p
                )
                .frame(width: 216, height: 98)

                Text("₹1,000 / MO · TIME MULTIPLIES")
                    .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                    .foregroundStyle(BrandColors.gold)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct TenKStepStackExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.35, staticPhase: 1.0, isPingPong: true) { phase in
            let p = reduceMotion ? 1.0 : phase
            VStack(spacing: 8) {
                Text("10% ANNUAL COMPOUNDING")
                    .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                    .tracking(0.8)
                    .foregroundStyle(BrandColors.gold)

                ReelAnimatedBarChart(
                    bars: [
                        ReelBarDatum(label: "Y0", fraction: 0.58, valueText: "₹10,000", color: BrandColors.informationalBlue),
                        ReelBarDatum(label: "Y1", fraction: 0.74, valueText: "₹11,000", color: BrandColors.positiveGreen),
                        ReelBarDatum(label: "Y2", fraction: 0.94, valueText: "₹12,100", capText: "+₹100", color: BrandColors.positiveGreen, isHighlighted: true)
                    ],
                    progress: p,
                    barWidth: 38,
                    maxBarHeight: 96,
                    spacing: 18
                )

                Text("BONUS ₹100 FROM Y1 INTEREST")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundStyle(BrandColors.mistNeutral)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct BasketPriceFlipExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.35, staticPhase: 1.0, isPingPong: true) { phase in
            let p = reduceMotion ? 1.0 : phase
            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(BrandColors.riskCoral.opacity(0.18))
                            .frame(width: 48, height: 48)
                        Image(systemName: "basket.fill")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(BrandColors.riskCoral)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("SAME GROCERY BASKET")
                            .font(.system(size: 9, weight: .heavy, design: .rounded))
                            .foregroundStyle(BrandColors.mistNeutral)
                        Text("6% INFLATION / YR")
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                            .foregroundStyle(BrandColors.riskCoral)
                    }
                }

                ReelAnimatedCounterLabel(
                    prefix: "₹",
                    fromValue: 10000,
                    toValue: 13382,
                    progress: p,
                    accentColor: BrandColors.riskCoral,
                    caption: "Y0 ₹10,000 -> Y5 ₹13,382"
                )

                HStack(spacing: 6) {
                    ReelMetricPill(value: "Y0: 10K", accentColor: BrandColors.mistNeutral)
                    ReelMetricPill(value: "Y3: 11.9K", accentColor: BrandColors.gold)
                    ReelMetricPill(value: "Y5: 13.4K", accentColor: BrandColors.riskCoral)
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct NominalVsRealBarExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.38, staticPhase: 0.9, isPingPong: true) { phase in
            let p = reduceMotion ? 0.9 : phase
            VStack(spacing: 12) {
                ReelMetricPill(
                    title: "YEAR 5 @ 6%",
                    value: "FACE vs REAL",
                    accentColor: BrandColors.gold
                )

                ReelHorizontalLaneGroup(
                    lanes: [
                        ReelBarDatum(
                            label: "Face Value",
                            fraction: 1.0,
                            valueText: "₹10,000",
                            color: BrandColors.gold
                        ),
                        ReelBarDatum(
                            label: "Real Power",
                            fraction: 0.747,
                            valueText: "₹7,473",
                            color: BrandColors.riskCoral
                        )
                    ],
                    progress: p,
                    barHeight: 14
                )
                .frame(width: 214)

                ReelRedFlagChip(
                    icon: "arrow.down.right",
                    text: "-25.3% PURCHASING POWER",
                    accentColor: BrandColors.riskCoral,
                    isHighlighted: true
                )
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct FourVsSixTugExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.36, staticPhase: 0.95, isPingPong: true) { phase in
            let p = reduceMotion ? 0.95 : phase
            VStack(spacing: 6) {
                HStack(spacing: 12) {
                    ReelMetricPill(value: "4% INT", accentColor: BrandColors.positiveGreen)
                    Text("vs")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(BrandColors.mistNeutral)
                    ReelMetricPill(value: "6% CPI", accentColor: BrandColors.riskCoral)
                }

                ReelGaugeNeedleDial(
                    needleFraction: 0.28,
                    valueLabel: "-2% REAL",
                    caption: "CPI WINS TUG",
                    positiveColor: BrandColors.positiveGreen,
                    negativeColor: BrandColors.riskCoral,
                    progress: p
                )
                .frame(height: 128)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct AssetShiftSteadyExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.4, staticPhase: 0.85, isPingPong: true) { phase in
            let p = reduceMotion ? 0.85 : phase
            let shift = Int((2000.0 * p).rounded())
            let cash = 8000 - shift
            let savings = 2000 + shift

            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    VStack(spacing: 3) {
                        Text("CASH")
                            .font(.system(size: 9, weight: .heavy, design: .rounded))
                            .foregroundStyle(BrandColors.mistNeutral)
                        Text("₹\(cash)")
                            .font(.system(size: 14, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(BrandColors.informationalBlue)
                    }
                    .frame(width: 84, height: 56)
                    .background(BrandColors.navyElevated.opacity(0.95))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(BrandColors.informationalBlue.opacity(0.6), lineWidth: 1.2)
                    )

                    VStack(spacing: 2) {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(BrandColors.gold)
                        Text("₹2K")
                            .font(.system(size: 9, weight: .heavy, design: .rounded))
                            .foregroundStyle(BrandColors.gold)
                    }

                    VStack(spacing: 3) {
                        Text("SAVINGS")
                            .font(.system(size: 9, weight: .heavy, design: .rounded))
                            .foregroundStyle(BrandColors.mistNeutral)
                        Text("₹\(savings)")
                            .font(.system(size: 14, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(BrandColors.positiveGreen)
                    }
                    .frame(width: 84, height: 56)
                    .background(BrandColors.navyElevated.opacity(0.95))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(BrandColors.positiveGreen.opacity(0.65), lineWidth: 1.2)
                    )
                }

                ReelMetricPill(
                    title: "NET WORTH",
                    value: "₹10,000 STEADY",
                    systemImage: "equal.circle.fill",
                    accentColor: BrandColors.gold,
                    isFilled: true
                )

                Text("SHIFTING ASSETS != GAIN OR LOSS")
                    .font(.system(size: 8.5, weight: .bold, design: .rounded))
                    .foregroundStyle(BrandColors.mistNeutral)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct LookalikeUrlSmsExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.44, staticPhase: 0.7, isPingPong: true) { phase in
            let p = reduceMotion ? 0.7 : phase
            let lensOffset = CGFloat((p - 0.5) * 44.0)

            VStack(spacing: 10) {
                ZStack {
                    ReelAlertMockupCard(
                        headerLabel: "SMISHING SMS",
                        senderText: "VK-BNKALT",
                        headline: "Blocked in 2h — Verify",
                        detailText: "http://bank-verify-login.in",
                        badgeText: "HTTP",
                        accentColor: BrandColors.riskCoral
                    )

                    Circle()
                        .stroke(BrandColors.gold, lineWidth: 2.2)
                        .background(Circle().fill(BrandColors.gold.opacity(0.12)))
                        .frame(width: 44, height: 44)
                        .offset(x: -38 + lensOffset, y: 24)
                }

                ReelRedFlagChip(
                    icon: "exclamationmark.triangle.fill",
                    text: "LOOKALIKE HTTP DOMAIN",
                    accentColor: BrandColors.riskCoral,
                    isHighlighted: true
                )
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct NewNumberColleagueExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.4, staticPhase: 0.85, isPingPong: true) { phase in
            let p = reduceMotion ? 0.85 : phase
            VStack(spacing: 10) {
                ZStack {
                    ReelAlertMockupCard(
                        headerLabel: "IMPERSONATION",
                        senderText: "Unknown · 'Colleague'",
                        headline: "New #, need ₹1,500 fast!",
                        detailText: "Will pay back tonight",
                        badgeText: "NEW #",
                        accentColor: BrandColors.riskCoral
                    )

                    if reduceMotion || p > 0.4 {
                        ReelStampOverlay(
                            text: "SPOOFABLE",
                            accentColor: BrandColors.riskCoral,
                            angleDegrees: -6
                        )
                        .offset(x: 42, y: 26)
                    }
                }

                ReelRedFlagChip(
                    icon: "person.fill.questionmark",
                    text: "CALLER ID CAN BE SPOOFED",
                    accentColor: BrandColors.gold,
                    isHighlighted: true
                )
            }
        }
        .accessibilityHidden(true)
    }
}

private struct ThirtyMinCountdownExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.5, staticPhase: 0.3, isPingPong: false) { phase in
            let secondsLeft = reduceMotion ? 1799 : max(1740, 1800 - Int(phase * 60))
            let mins = secondsLeft / 60
            let secs = secondsLeft % 60
            let clockText = String(format: "%02d:%02d", mins, secs)

            VStack(spacing: 10) {
                VStack(spacing: 6) {
                    Text(clockText)
                        .font(.system(size: 26, weight: .black, design: .monospaced))
                        .monospacedDigit()
                        .foregroundStyle(BrandColors.riskCoral)
                    Text("35% GUARANTEED RETURNS")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .foregroundStyle(BrandColors.ivory)
                    Text("ACT BEFORE TIMER HITS ZERO")
                        .font(.system(size: 8.5, weight: .bold, design: .rounded))
                        .foregroundStyle(BrandColors.gold)
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 16)
                .frame(width: 214)
                .background(BrandColors.navyElevated.opacity(0.95))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(BrandColors.riskCoral.opacity(0.75), lineWidth: 1.5)
                )

                ReelRedFlagChip(
                    icon: "flame.fill",
                    text: "URGENCY + GREED MANIPULATION",
                    accentColor: BrandColors.riskCoral,
                    isHighlighted: true
                )
            }
        }
        .accessibilityHidden(true)
    }
}

private struct CashbackCollectCardExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.42, staticPhase: 0.8, isPingPong: true) { phase in
            let highlight = reduceMotion || phase > 0.45
            VStack(spacing: 10) {
                ReelAlertMockupCard(
                    headerLabel: "UPI COLLECT",
                    senderText: "unknown@upi",
                    headline: "Pay ₹2,400? (Cashback)",
                    detailText: "Authorize with UPI PIN",
                    badgeText: "COLLECT",
                    accentColor: BrandColors.riskCoral
                )

                HStack(spacing: 6) {
                    Image(systemName: "key.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(BrandColors.navy)
                    Text("PIN = YOU PAY ₹2,400")
                        .font(.system(size: 10.5, weight: .black, design: .rounded))
                        .foregroundStyle(BrandColors.navy)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(highlight ? BrandColors.riskCoral : BrandColors.gold)
                .clipShape(Capsule())
            }
        }
        .accessibilityHidden(true)
    }
}

private struct UnlockFeeLossExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.36, staticPhase: 0.9, isPingPong: true) { phase in
            let p = reduceMotion ? 0.9 : phase
            VStack(spacing: 10) {
                ReelAlertMockupCard(
                    headerLabel: "ADVANCE FEE",
                    senderText: "reward-desk@claim",
                    headline: "Pay ₹1,000 to unlock ₹50,000",
                    detailText: "Fake release fee demand",
                    badgeText: "FAKE",
                    accentColor: BrandColors.riskCoral,
                    isStruckThrough: reduceMotion || p > 0.35
                )

                ReelMetricPill(
                    title: "REALITY",
                    value: "-₹1,000 NET LOSS",
                    systemImage: "xmark.octagon.fill",
                    accentColor: BrandColors.riskCoral
                )
            }
        }
        .accessibilityHidden(true)
    }
}

private struct CancelDebitOtpExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.44, staticPhase: 0.85, isPingPong: true) { phase in
            let unlocked = reduceMotion || phase > 0.48
            VStack(spacing: 10) {
                HStack(spacing: 8) {
                    VStack(spacing: 4) {
                        Image(systemName: "phone.arrow.up.right.fill")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(BrandColors.riskCoral)
                        Text("CALLER")
                            .font(.system(size: 9, weight: .heavy, design: .rounded))
                            .foregroundStyle(BrandColors.riskCoral)
                        Text("'Read OTP to cancel debit'")
                            .font(.system(size: 9, weight: .semibold, design: .rounded))
                            .foregroundStyle(BrandColors.ivory)
                            .multilineTextAlignment(.center)
                    }
                    .padding(8)
                    .frame(width: 102, height: 82)
                    .background(BrandColors.navyElevated.opacity(0.94))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(BrandColors.riskCoral.opacity(0.65), lineWidth: 1.2)
                    )

                    VStack(spacing: 4) {
                        Image(systemName: unlocked ? "lock.open.fill" : "lock.fill")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(unlocked ? BrandColors.riskCoral : BrandColors.gold)
                        Text("SMS OTP")
                            .font(.system(size: 9, weight: .heavy, design: .rounded))
                            .foregroundStyle(BrandColors.gold)
                        Text("482910")
                            .font(.system(size: 13, weight: .black, design: .monospaced))
                            .foregroundStyle(BrandColors.ivory)
                    }
                    .padding(8)
                    .frame(width: 102, height: 82)
                    .background(BrandColors.navyElevated.opacity(0.94))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(BrandColors.gold.opacity(0.65), lineWidth: 1.2)
                    )
                }

                ReelStampOverlay(
                    text: unlocked ? "ACCOUNT UNLOCKED" : "NEVER SHARE OTP",
                    accentColor: BrandColors.riskCoral,
                    angleDegrees: 0
                )
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

// MARK: - Scam Alerts (22–24)

private struct KycThreeFlagScanExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.4, staticPhase: 0.9, isPingPong: false) { phase in
            let p = reduceMotion ? 0.9 : phase
            let activeIndex = reduceMotion ? 2 : min(2, Int(p * 3.0))

            VStack(spacing: 8) {
                Text("3-POINT KYC RED FLAG SCAN")
                    .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                    .tracking(0.8)
                    .foregroundStyle(BrandColors.gold)

                VStack(alignment: .leading, spacing: 7) {
                    ReelRedFlagChip(
                        icon: "clock.badge.exclamationmark",
                        text: "1. 2h Suspension Threat",
                        accentColor: BrandColors.riskCoral,
                        isHighlighted: reduceMotion || activeIndex == 0
                    )
                    ReelRedFlagChip(
                        icon: "person.crop.circle.badge.xmark",
                        text: "2. Personal Mobile #",
                        accentColor: BrandColors.riskCoral,
                        isHighlighted: reduceMotion || activeIndex == 1
                    )
                    ReelRedFlagChip(
                        icon: "link",
                        text: "3. Unfamiliar HTTP Link",
                        accentColor: BrandColors.riskCoral,
                        isHighlighted: reduceMotion || activeIndex == 2
                    )
                }
                .padding(10)
                .frame(width: 214, alignment: .leading)
                .background(BrandColors.navyElevated.opacity(0.92))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(BrandColors.riskCoral.opacity(0.55), lineWidth: 1.2)
                )
            }
        }
        .accessibilityHidden(true)
    }
}

private struct NoPriorOrderCheckExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.38, staticPhase: 0.85, isPingPong: true) { phase in
            let p = reduceMotion ? 0.85 : phase
            VStack(spacing: 10) {
                VStack(spacing: 6) {
                    HStack {
                        Image(systemName: "bag.badge.questionmark")
                            .foregroundStyle(BrandColors.gold)
                        Text("ORDER HISTORY")
                            .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                            .foregroundStyle(BrandColors.ivory)
                        Spacer()
                        Text("NO MATCH")
                            .font(.system(size: 9.5, weight: .black, design: .rounded))
                            .foregroundStyle(BrandColors.riskCoral)
                    }
                    Divider().overlay(Color.white.opacity(0.14))
                    HStack {
                        Image(systemName: "at.badge.minus")
                            .foregroundStyle(BrandColors.riskCoral)
                        Text("SENDER HANDLE")
                            .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                            .foregroundStyle(BrandColors.ivory)
                        Spacer()
                        Text("Personal @upi")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .foregroundStyle(BrandColors.riskCoral)
                    }
                }
                .padding(12)
                .frame(width: 214)
                .background(BrandColors.navyElevated.opacity(0.95))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(BrandColors.riskCoral.opacity(reduceMotion ? 0.65 : (0.4 + 0.45 * p)), lineWidth: 1.4)
                )

                ReelStampOverlay(
                    text: "FAKE REFUND",
                    accentColor: BrandColors.riskCoral,
                    angleDegrees: -5
                )
            }
        }
        .accessibilityHidden(true)
    }
}

private struct EscalatingFeeLadderExampleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.36, staticPhase: 1.0, isPingPong: true) { phase in
            let p = reduceMotion ? 1.0 : phase
            VStack(spacing: 8) {
                ReelRedFlagChip(
                    icon: "timer",
                    text: "00:14:59 · PAY TO UNLOCK",
                    accentColor: BrandColors.gold,
                    isHighlighted: true
                )

                ReelAnimatedBarChart(
                    bars: [
                        ReelBarDatum(label: "Step 1", fraction: 0.36, valueText: "₹1,000", color: BrandColors.gold),
                        ReelBarDatum(label: "Step 2", fraction: 0.66, valueText: "₹5,000", color: BrandColors.riskCoral),
                        ReelBarDatum(label: "End", fraction: 0.96, valueText: "LOSS", color: BrandColors.riskCoral, isHighlighted: true)
                    ],
                    progress: p,
                    barWidth: 36,
                    maxBarHeight: 88,
                    spacing: 18
                )

                Text("ESCALATING FEE DEMANDS")
                    .font(.system(size: 9, weight: .heavy, design: .rounded))
                    .foregroundStyle(BrandColors.riskCoral)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

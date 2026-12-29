import SwiftUI

/// Scene 3 (Rule / Key Takeaway) visual beat renderer for all 24 LEARN Reels.
/// Renders topic-matched Finance-Creator rule badges, hurdles, and safety gates inside Zone 2 (`248 × 224`)
/// while honoring `accessibilityReduceMotion` and LTR directional invariance.
public struct LearnReelRuleBeatView: View {
    private let kind: ReelRuleBeatKind

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(itemID: String, world: WorldIdentifier? = nil) {
        _ = world
        self.kind = ReelRuleBeatKind.resolve(id: itemID)
    }

    public init(kind: ReelRuleBeatKind) {
        self.kind = kind
    }

    public var body: some View {
        ReelStageCanvas(width: 248, height: 224, forceLTR: true) {
            Group {
                switch kind {
                // Lessons (7)
                case .pauseOfficialAppRule:
                    PauseOfficialAppRuleView()
                case .noPinReceive1930Rule:
                    NoPinReceive1930RuleView()
                case .threeStepVerifyRule:
                    ThreeStepVerifyRuleView()
                case .timeHorizonCurveRule:
                    TimeHorizonCurveRuleView()
                case .clearInflationHurdleRule:
                    ClearInflationHurdleRuleView()
                case .compareTwoPathsRule:
                    CompareTwoPathsRuleView()
                case .nextStepHorizonRule:
                    NextStepHorizonRuleView()

                // Financial Concepts (14)
                case .askWhatElseRule:
                    AskWhatElseRuleView()
                case .liquidBufferLayerRule:
                    LiquidBufferLayerRuleView()
                case .startDayOneRule:
                    StartDayOneRuleView()
                case .compoundCompassRule:
                    CompoundCompassRuleView()
                case .inflationAdjustedGoalRule:
                    InflationAdjustedGoalRuleView()
                case .todaysRupeeRulerRule:
                    TodaysRupeeRulerRuleView()
                case .positiveRealTargetRule:
                    PositiveRealTargetRuleView()
                case .netWorthPlusLiquidityRule:
                    NetWorthPlusLiquidityRuleView()
                case .httpsOfficialCheckRule:
                    HttpsOfficialCheckRuleView()
                case .savedContactsRouteRule:
                    SavedContactsRouteRuleView()
                case .coolDownRingRule:
                    CoolDownRingRuleView()
                case .pinOutboundShieldRule:
                    PinOutboundShieldRuleView()
                case .zeroUpfrontFeeRule:
                    ZeroUpfrontFeeRuleView()
                case .bankNeverAsksOtpRule:
                    BankNeverAsksOtpRuleView()

                // Scam Alerts (3)
                case .blockAndOfficialAppRule:
                    BlockAndOfficialAppRuleView()
                case .declineBlockCollectRule:
                    DeclineBlockCollectRuleView()
                case .verifyRegulator1930Rule:
                    VerifyRegulator1930RuleView()
                }
            }
            .opacity(reduceMotion ? 1.0 : 1.0)
        }
    }
}

// MARK: - Lessons (1–7)

private struct PauseOfficialAppRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.4, staticPhase: 0.9, isPingPong: true) { phase in
            let p = reduceMotion ? 0.9 : phase
            VStack(spacing: 12) {
                HStack(spacing: 10) {
                    VStack(spacing: 4) {
                        ZStack {
                            Circle()
                                .fill(BrandColors.riskCoral.opacity(0.18))
                                .frame(width: 48, height: 48)
                            Image(systemName: "link")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(BrandColors.mistNeutral)
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(BrandColors.riskCoral)
                                .offset(x: 16, y: -16)
                        }
                        Text("SMS LINK")
                            .font(.system(size: 9, weight: .heavy, design: .rounded))
                            .foregroundStyle(BrandColors.riskCoral)
                    }

                    Image(systemName: "arrow.triangle.turn.up.right.diamond.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(BrandColors.gold)
                        .scaleEffect(reduceMotion ? 1.0 : (0.94 + 0.1 * p))

                    VStack(spacing: 4) {
                        ZStack {
                            Circle()
                                .fill(BrandColors.positiveGreen.opacity(0.22))
                                .frame(width: 54, height: 54)
                                .overlay(
                                    Circle()
                                        .stroke(BrandColors.positiveGreen, lineWidth: 1.8)
                                )
                            Image(systemName: "building.columns.fill")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundStyle(BrandColors.positiveGreen)
                        }
                        Text("OFFICIAL APP")
                            .font(.system(size: 9, weight: .heavy, design: .rounded))
                            .foregroundStyle(BrandColors.positiveGreen)
                    }
                }

                ReelMetricPill(
                    title: "RULE",
                    value: "PAUSE & OPEN OFFICIAL APP",
                    systemImage: "hand.raised.fill",
                    accentColor: BrandColors.positiveGreen
                )
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct NoPinReceive1930RuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 12) {
            ReelMetricPill(
                title: "UPI SAFETY",
                value: "NO PIN TO RECEIVE",
                systemImage: "lock.slash.fill",
                accentColor: BrandColors.positiveGreen,
                isFilled: true
            )

            ReelHelplineBeacon(
                codeText: "1930",
                subtitle: "CYBER HELPLINE",
                icon: "phone.badge.checkmark.fill",
                accentColor: BrandColors.gold
            )
            .frame(height: 92)

            Text("REPORT FRAUD IMMEDIATELY")
                .font(.system(size: 9, weight: .heavy, design: .rounded))
                .tracking(0.7)
                .foregroundStyle(reduceMotion ? BrandColors.mistNeutral : BrandColors.ivory.opacity(0.86))
        }
        .accessibilityHidden(true)
    }
}

private struct ThreeStepVerifyRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.35, staticPhase: 1.0, isPingPong: false) { phase in
            let p = reduceMotion ? 1.0 : phase
            VStack(spacing: 12) {
                ReelMetricPill(
                    title: "HABIT",
                    value: "3-STEP VERIFY",
                    systemImage: "checkmark.shield.fill",
                    accentColor: BrandColors.positiveGreen
                )

                ReelStepTimelineTrack(
                    nodes: [
                        ReelStepNode(label: "1. Stop", icon: "hand.raised.fill", color: BrandColors.gold),
                        ReelStepNode(label: "2. Call Saved #", icon: "phone.fill", color: BrandColors.positiveGreen),
                        ReelStepNode(label: "3. Confirm", icon: "checkmark.seal.fill", color: BrandColors.positiveGreen)
                    ],
                    progress: p,
                    connectorColor: BrandColors.positiveGreen
                )
                .frame(width: 224)

                Text("NEVER USE CALLER'S LINK OR #")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundStyle(BrandColors.mistNeutral)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct TimeHorizonCurveRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.34, staticPhase: 1.0, isPingPong: true) { phase in
            let p = reduceMotion ? 1.0 : phase
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    ReelMetricPill(value: "Y1", accentColor: BrandColors.mistNeutral)
                    ReelMetricPill(value: "Y5", accentColor: BrandColors.gold)
                    ReelMetricPill(value: "Y10", accentColor: BrandColors.positiveGreen, isFilled: true)
                }

                ZStack(alignment: .topTrailing) {
                    ReelDualCurveChart(
                        primaryPoints: [
                            CGPoint(x: 0.05, y: 0.12),
                            CGPoint(x: 0.35, y: 0.25),
                            CGPoint(x: 0.68, y: 0.52),
                            CGPoint(x: 0.94, y: 0.90)
                        ],
                        primaryColor: BrandColors.positiveGreen,
                        fillDivergence: false,
                        progress: p
                    )
                    .frame(width: 212, height: 94)

                    Circle()
                        .stroke(BrandColors.gold.opacity(reduceMotion ? 0.6 : 0.75), lineWidth: 1.5)
                        .frame(width: 26, height: 26)
                        .offset(x: -2, y: 2)
                }

                Text("TIME × CONSISTENCY = SNOWBALL")
                    .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                    .foregroundStyle(BrandColors.gold)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct ClearInflationHurdleRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.36, staticPhase: 1.0, isPingPong: true) { phase in
            let p = reduceMotion ? 1.0 : phase
            VStack(spacing: 8) {
                ReelMetricPill(
                    title: "RULE",
                    value: "CLEAR THE CPI HURDLE",
                    systemImage: "arrow.up.forward.circle.fill",
                    accentColor: BrandColors.positiveGreen
                )

                ReelDualCurveChart(
                    primaryPoints: [
                        CGPoint(x: 0.05, y: 0.18),
                        CGPoint(x: 0.35, y: 0.44),
                        CGPoint(x: 0.68, y: 0.68),
                        CGPoint(x: 0.95, y: 0.88)
                    ],
                    primaryColor: BrandColors.positiveGreen,
                    fillDivergence: false,
                    progress: p,
                    hurdleFraction: 0.52,
                    hurdleLabel: "6% CPI"
                )
                .frame(width: 214, height: 102)

                Text("JUDGE GROWTH IN REAL VALUE")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundStyle(BrandColors.mistNeutral)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct CompareTwoPathsRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.36, staticPhase: 0.95, isPingPong: true) { phase in
            let p = reduceMotion ? 0.95 : phase
            VStack(spacing: 8) {
                ReelBranchForkDiagram(
                    originText: "CHOICE",
                    upperText: "GROW",
                    upperColor: BrandColors.positiveGreen,
                    lowerText: "SPEND",
                    lowerColor: BrandColors.riskCoral,
                    progress: p
                )
                .frame(height: 138)

                ReelMetricPill(
                    title: "CHECK",
                    value: "WHAT YOU GIVE UP",
                    systemImage: "scale.3d",
                    accentColor: BrandColors.gold,
                    isFilled: true
                )
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct NextStepHorizonRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.38, staticPhase: 0.9, isPingPong: true) { phase in
            let p = reduceMotion ? 0.9 : phase
            VStack(spacing: 12) {
                ReelStepTimelineTrack(
                    nodes: [
                        ReelStepNode(label: "Today", icon: "circle.fill", color: BrandColors.gold),
                        ReelStepNode(label: "+1 Step", icon: "scope", color: BrandColors.positiveGreen),
                        ReelStepNode(label: "Stability", icon: "shield.checkered", color: BrandColors.positiveGreen)
                    ],
                    progress: p,
                    connectorColor: BrandColors.gold
                )
                .frame(width: 222)

                ReelMetricPill(
                    title: "RULE",
                    value: "THINK ONE STEP AHEAD",
                    systemImage: "binoculars.fill",
                    accentColor: BrandColors.gold
                )
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

// MARK: - Financial Concepts (8–21)

private struct AskWhatElseRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.28, staticPhase: 0.0, isPingPong: false) { phase in
            let rotation = reduceMotion ? 0.0 : phase * 360.0
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .stroke(BrandColors.gold.opacity(0.35), style: StrokeStyle(lineWidth: 2, dash: [6, 6]))
                        .frame(width: 146, height: 146)

                    orbitIcon("shield.fill", color: BrandColors.positiveGreen, baseAngle: 0 + rotation)
                    orbitIcon("chart.line.uptrend.xyaxis", color: BrandColors.gold, baseAngle: 120 + rotation)
                    orbitIcon("banknote.fill", color: BrandColors.informationalBlue, baseAngle: 240 + rotation)

                    ReelMetricPill(
                        value: "₹ COULD DO?",
                        accentColor: BrandColors.gold,
                        isFilled: true
                    )
                }
                .frame(height: 156)

                Text("COMPARE ALTERNATIVES FIRST")
                    .font(.system(size: 9, weight: .heavy, design: .rounded))
                    .foregroundStyle(BrandColors.mistNeutral)
            }
        }
        .accessibilityHidden(true)
    }

    private func orbitIcon(_ name: String, color: Color, baseAngle: Double) -> some View {
        let rad = baseAngle * .pi / 180.0
        return Circle()
            .fill(BrandColors.navyElevated)
            .frame(width: 34, height: 34)
            .overlay(Circle().stroke(color, lineWidth: 1.5))
            .overlay(
                Image(systemName: name)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(color)
            )
            .offset(x: CGFloat(cos(rad) * 72.0), y: CGFloat(sin(rad) * 72.0))
    }
}

private struct LiquidBufferLayerRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.45, staticPhase: 0.65, isPingPong: true) { phase in
            let waveShift = reduceMotion ? 0.0 : (phase - 0.5) * 6.0
            VStack(spacing: 10) {
                VStack(spacing: 2) {
                    VStack(spacing: 3) {
                        HStack(spacing: 4) {
                            Image(systemName: "drop.fill")
                                .font(.system(size: 11, weight: .bold))
                            Text("LIQUID EMERGENCY LAYER")
                                .font(.system(size: 9.5, weight: .black, design: .rounded))
                        }
                        .foregroundStyle(BrandColors.navy)
                        Text("INSTANT ACCESS")
                            .font(.system(size: 8.5, weight: .bold, design: .rounded))
                            .foregroundStyle(BrandColors.navy.opacity(0.8))
                    }
                    .frame(width: 174, height: 52)
                    .background(BrandColors.positiveGreen)
                    .offset(y: CGFloat(waveShift * 0.4))

                    VStack(spacing: 2) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(BrandColors.gold)
                        Text("LONG-TERM LOCKED")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundStyle(BrandColors.mistNeutral)
                    }
                    .frame(width: 174, height: 64)
                    .background(BrandColors.navyMuted)
                }
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(BrandColors.positiveGreen.opacity(0.75), lineWidth: 1.8)
                )

                Text("KEEP TOP BUFFER LIQUID")
                    .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                    .foregroundStyle(BrandColors.positiveGreen)
            }
        }
        .accessibilityHidden(true)
    }
}

private struct StartDayOneRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.4, staticPhase: 0.95, isPingPong: true) { phase in
            let p = reduceMotion ? 0.95 : phase
            VStack(spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: "stopwatch.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(BrandColors.gold)
                    Text("DAY 1")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundStyle(BrandColors.ivory)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(BrandColors.navyElevated)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(BrandColors.gold.opacity(0.7), lineWidth: 1.4))

                ReelDualCurveChart(
                    primaryPoints: [
                        CGPoint(x: 0.06, y: 0.14),
                        CGPoint(x: 0.36, y: 0.32),
                        CGPoint(x: 0.68, y: 0.60),
                        CGPoint(x: 0.94, y: 0.92)
                    ],
                    primaryColor: BrandColors.positiveGreen,
                    fillDivergence: false,
                    progress: p
                )
                .frame(width: 204, height: 74)

                ReelMetricPill(
                    value: "TIME × HABIT",
                    systemImage: "sparkles",
                    accentColor: BrandColors.positiveGreen
                )
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct CompoundCompassRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.38, staticPhase: 0.85, isPingPong: true) { phase in
            let p = reduceMotion ? 0.85 : phase
            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    VStack(spacing: 6) {
                        Image(systemName: "arrow.up.right.circle.fill")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(BrandColors.positiveGreen)
                        Text("SAVINGS ↑")
                            .font(.system(size: 10, weight: .black, design: .rounded))
                            .foregroundStyle(BrandColors.positiveGreen)
                        Text("Works FOR you")
                            .font(.system(size: 9, weight: .semibold, design: .rounded))
                            .foregroundStyle(BrandColors.ivory)
                    }
                    .padding(10)
                    .frame(width: 104, height: 96)
                    .background(BrandColors.navyElevated.opacity(0.95))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(BrandColors.positiveGreen.opacity(reduceMotion ? 0.75 : (0.45 + 0.4 * p)), lineWidth: 1.5)
                    )

                    VStack(spacing: 6) {
                        Image(systemName: "arrow.down.right.circle.fill")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(BrandColors.riskCoral)
                        Text("DEBT ↓")
                            .font(.system(size: 10, weight: .black, design: .rounded))
                            .foregroundStyle(BrandColors.riskCoral)
                        Text("Works AGAINST you")
                            .font(.system(size: 9, weight: .semibold, design: .rounded))
                            .foregroundStyle(BrandColors.ivory)
                    }
                    .padding(10)
                    .frame(width: 104, height: 96)
                    .background(BrandColors.navyElevated.opacity(0.95))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(BrandColors.riskCoral.opacity(0.65), lineWidth: 1.3)
                    )
                }

                ReelMetricPill(
                    title: "COMPASS",
                    value: "AIM COMPOUNDING UP",
                    accentColor: BrandColors.gold
                )
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct InflationAdjustedGoalRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.36, staticPhase: 0.85, isPingPong: true) { phase in
            let p = reduceMotion ? 0.85 : phase
            let lift = reduceMotion ? -8.0 : (-12.0 * p)

            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .stroke(BrandColors.riskCoral.opacity(0.45), style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
                        .frame(width: 112, height: 112)
                    Circle()
                        .stroke(BrandColors.gold.opacity(0.7), lineWidth: 2)
                        .frame(width: 82, height: 82)
                        .offset(y: CGFloat(lift * 0.4))

                    VStack(spacing: 4) {
                        Image(systemName: "flag.checkered")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(BrandColors.gold)
                        Text("GOAL +6%/YR")
                            .font(.system(size: 9.5, weight: .black, design: .rounded))
                            .foregroundStyle(BrandColors.ivory)
                    }
                    .offset(y: CGFloat(lift * 0.5))
                }
                .frame(height: 120)

                ReelMetricPill(
                    title: "TARGET",
                    value: "PRICE IN INFLATION",
                    systemImage: "target",
                    accentColor: BrandColors.gold
                )
            }
        }
        .accessibilityHidden(true)
    }
}

private struct TodaysRupeeRulerRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.38, staticPhase: 0.85, isPingPong: true) { phase in
            let p = reduceMotion ? 0.85 : phase
            let lensX = -52.0 + 104.0 * p

            VStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(BrandColors.navyElevated.opacity(0.95))
                        .frame(width: 214, height: 74)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(BrandColors.gold.opacity(0.55), lineWidth: 1.3)
                        )

                    HStack(spacing: 10) {
                        ForEach(0..<11, id: \.self) { tick in
                            Rectangle()
                                .fill(tick.isMultiple(of: 2) ? BrandColors.gold : BrandColors.mistTertiary)
                                .frame(width: 2, height: tick.isMultiple(of: 2) ? 22 : 12)
                        }
                    }
                    .offset(y: 18)

                    HStack {
                        Text("REAL VALUE")
                            .font(.system(size: 9.5, weight: .black, design: .rounded))
                            .foregroundStyle(BrandColors.positiveGreen)
                        Spacer()
                        Text("NOMINAL")
                            .font(.system(size: 9.5, weight: .bold, design: .rounded))
                            .foregroundStyle(BrandColors.mistNeutral)
                    }
                    .padding(.horizontal, 14)
                    .offset(y: -16)

                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(BrandColors.positiveGreen, lineWidth: 2)
                        .frame(width: 56, height: 54)
                        .offset(x: CGFloat(lensX))
                }

                ReelMetricPill(
                    title: "RULER",
                    value: "MEASURE IN TODAY'S ₹",
                    systemImage: "ruler.fill",
                    accentColor: BrandColors.positiveGreen
                )
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct PositiveRealTargetRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.36, staticPhase: 1.0, isPingPong: true) { phase in
            let p = reduceMotion ? 1.0 : phase
            VStack(spacing: 8) {
                ReelMetricPill(
                    title: "GOAL",
                    value: "REAL RETURN > 0%",
                    systemImage: "checkmark.circle.fill",
                    accentColor: BrandColors.positiveGreen,
                    isFilled: true
                )

                ReelDualCurveChart(
                    primaryPoints: [
                        CGPoint(x: 0.06, y: 0.22),
                        CGPoint(x: 0.38, y: 0.56),
                        CGPoint(x: 0.72, y: 0.76),
                        CGPoint(x: 0.94, y: 0.90)
                    ],
                    primaryColor: BrandColors.positiveGreen,
                    fillDivergence: false,
                    progress: p,
                    hurdleFraction: 0.48,
                    hurdleLabel: "INFLATION"
                )
                .frame(width: 214, height: 96)

                Text("BEAT INFLATION TO GROW WEALTH")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundStyle(BrandColors.mistNeutral)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct NetWorthPlusLiquidityRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.38, staticPhase: 0.9, isPingPong: true) { phase in
            let p = reduceMotion ? 0.9 : phase
            VStack(spacing: 12) {
                ReelHorizontalLaneGroup(
                    lanes: [
                        ReelBarDatum(
                            label: "Assets - Debt",
                            fraction: 0.88,
                            valueText: "NET WORTH",
                            color: BrandColors.gold
                        ),
                        ReelBarDatum(
                            label: "Cash Access",
                            fraction: 0.74,
                            valueText: "LIQUIDITY",
                            color: BrandColors.positiveGreen
                        )
                    ],
                    progress: p,
                    barHeight: 13
                )
                .frame(width: 214)

                ReelMetricPill(
                    title: "RULE",
                    value: "TRACK BOTH TOGETHER",
                    systemImage: "slider.horizontal.3",
                    accentColor: BrandColors.gold
                )
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct HttpsOfficialCheckRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 10) {
            ReelVerificationShieldBadge(
                icon: "lock.fill",
                title: "HTTPS OFFICIAL APP",
                subtitle: "BLOCK SMS CREDENTIAL LINKS",
                accentColor: BrandColors.positiveGreen,
                showOrbitRing: true
            )
            .opacity(reduceMotion ? 1.0 : 1.0)
        }
        .accessibilityHidden(true)
    }
}

private struct SavedContactsRouteRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.4, staticPhase: 0.9, isPingPong: true) { phase in
            let p = reduceMotion ? 0.9 : phase
            VStack(spacing: 12) {
                HStack(spacing: 10) {
                    VStack(spacing: 4) {
                        Image(systemName: "bubble.left.and.bubble.right.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(BrandColors.riskCoral)
                        Text("NEW # CHAT")
                            .font(.system(size: 9, weight: .heavy, design: .rounded))
                            .strikethrough(true, color: BrandColors.riskCoral)
                            .foregroundStyle(BrandColors.mistNeutral)
                    }
                    .frame(width: 84, height: 64)
                    .background(BrandColors.navyElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(BrandColors.riskCoral.opacity(0.5), lineWidth: 1.2)
                    )

                    Image(systemName: "arrow.right")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(BrandColors.positiveGreen)
                        .offset(x: reduceMotion ? 0 : CGFloat((p - 0.5) * 6.0))

                    VStack(spacing: 4) {
                        Image(systemName: "person.crop.circle.badge.checkmark")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(BrandColors.positiveGreen)
                        Text("SAVED CONTACTS")
                            .font(.system(size: 8.5, weight: .black, design: .rounded))
                            .foregroundStyle(BrandColors.positiveGreen)
                            .multilineTextAlignment(.center)
                    }
                    .frame(width: 96, height: 64)
                    .background(BrandColors.navyElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(BrandColors.positiveGreen.opacity(0.8), lineWidth: 1.6)
                    )
                }

                ReelMetricPill(
                    title: "VERIFY",
                    value: "ROUTE TO SAVED #",
                    systemImage: "phone.fill",
                    accentColor: BrandColors.positiveGreen
                )
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct CoolDownRingRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.3, staticPhase: 0.85, isPingPong: true) { phase in
            let p = reduceMotion ? 0.85 : phase
            let ringScale = reduceMotion ? 1.0 : (0.9 + 0.14 * p)
            let ringColor = (reduceMotion || p > 0.5) ? BrandColors.positiveGreen : BrandColors.riskCoral

            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .stroke(ringColor.opacity(0.28), lineWidth: 2.5)
                        .frame(width: 138, height: 138)
                        .scaleEffect(ringScale)
                    Circle()
                        .fill(ringColor.opacity(0.16))
                        .frame(width: 98, height: 98)
                        .overlay(Circle().stroke(ringColor, lineWidth: 2))
                    VStack(spacing: 3) {
                        Image(systemName: "pause.circle.fill")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(ringColor)
                        Text("PAUSE")
                            .font(.system(size: 11, weight: .black, design: .rounded))
                            .foregroundStyle(BrandColors.ivory)
                    }
                }
                .frame(height: 142)

                ReelMetricPill(
                    value: "EMOTION + URGENCY = PAUSE",
                    accentColor: ringColor
                )
            }
        }
        .accessibilityHidden(true)
    }
}

private struct PinOutboundShieldRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 12) {
            ReelMetricPill(
                title: "UPI RULE",
                value: "PIN -> SEND ONLY",
                systemImage: "arrow.up.right.circle.fill",
                accentColor: BrandColors.gold
            )

            HStack(spacing: 8) {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(BrandColors.navy)
                Text("DECLINE COLLECT")
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundStyle(BrandColors.navy)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(BrandColors.positiveGreen)
            .clipShape(Capsule())
            .shadow(color: BrandColors.positiveGreen.opacity(reduceMotion ? 0.35 : 0.55), radius: 10)

            Text("NO PIN FOR REFUNDS OR CASHBACK")
                .font(.system(size: 9, weight: .bold, design: .rounded))
                .foregroundStyle(BrandColors.mistNeutral)
        }
        .accessibilityHidden(true)
    }
}

private struct ZeroUpfrontFeeRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 10) {
            ReelVerificationShieldBadge(
                icon: "indianrupeesign.circle.fill",
                title: "AUTO CREDIT · ₹0 FEE",
                subtitle: "REAL REFUNDS NEVER CHARGE",
                accentColor: BrandColors.positiveGreen,
                showOrbitRing: false
            )
            .opacity(reduceMotion ? 1.0 : 1.0)
        }
        .accessibilityHidden(true)
    }
}

private struct BankNeverAsksOtpRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.4, staticPhase: 0.85, isPingPong: true) { phase in
            let p = reduceMotion ? 0.85 : phase
            VStack(spacing: 12) {
                VStack(spacing: 8) {
                    HStack(spacing: 8) {
                        ForEach(0..<6, id: \.self) { _ in
                            Circle()
                                .fill(BrandColors.positiveGreen)
                                .frame(width: 10, height: 10)
                        }
                    }
                    HStack(spacing: 6) {
                        Image(systemName: "lock.shield.fill")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(BrandColors.positiveGreen)
                        Text("SEALED VAULT")
                            .font(.system(size: 11, weight: .black, design: .rounded))
                            .foregroundStyle(BrandColors.ivory)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(BrandColors.navyElevated.opacity(0.95))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(BrandColors.positiveGreen.opacity(reduceMotion ? 0.75 : (0.5 + 0.4 * p)), lineWidth: 1.6)
                )

                ReelMetricPill(
                    value: "BANK NEVER ASKS OTP / PIN",
                    systemImage: "eye.slash.fill",
                    accentColor: BrandColors.positiveGreen,
                    isFilled: true
                )
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Scam Alerts (22–24)

private struct BlockAndOfficialAppRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.36, staticPhase: 1.0, isPingPong: false) { phase in
            let p = reduceMotion ? 1.0 : phase
            VStack(spacing: 12) {
                ReelStepTimelineTrack(
                    nodes: [
                        ReelStepNode(label: "Ignore Link", icon: "link.badge.plus", color: BrandColors.riskCoral),
                        ReelStepNode(label: "Block Sender", icon: "hand.raised.slash.fill", color: BrandColors.gold),
                        ReelStepNode(label: "Bank App", icon: "building.columns.fill", color: BrandColors.positiveGreen)
                    ],
                    progress: p,
                    connectorColor: BrandColors.positiveGreen
                )
                .frame(width: 224)

                ReelMetricPill(
                    title: "KYC CHECK",
                    value: "ONLY INSIDE OFFICIAL APP",
                    systemImage: "checkmark.seal.fill",
                    accentColor: BrandColors.positiveGreen
                )
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private struct DeclineBlockCollectRuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelPulsePhaseView(speed: 0.42, staticPhase: 0.85, isPingPong: true) { phase in
            let scale = reduceMotion ? 1.0 : (0.96 + 0.06 * phase)
            VStack(spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: "lock.shield.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(BrandColors.navy)
                    Text("DECLINE & BLOCK")
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .foregroundStyle(BrandColors.navy)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(BrandColors.positiveGreen)
                .clipShape(Capsule())
                .scaleEffect(scale)
                .shadow(color: BrandColors.positiveGreen.opacity(0.45), radius: 10)

                ReelMetricPill(
                    title: "PROTECTED",
                    value: "₹0 DEBITED",
                    systemImage: "checkmark.circle.fill",
                    accentColor: BrandColors.gold
                )
            }
        }
        .accessibilityHidden(true)
    }
}

private struct VerifyRegulator1930RuleView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 10) {
            ReelMetricPill(
                title: "INVESTMENT",
                value: "VERIFY REGULATOR",
                systemImage: "checkmark.seal.fill",
                accentColor: BrandColors.positiveGreen,
                isFilled: true
            )

            ReelHelplineBeacon(
                codeText: "1930",
                subtitle: "HELPLINE",
                icon: "phone.badge.checkmark.fill",
                accentColor: BrandColors.gold
            )
            .frame(height: 90)

            Text("NO FEES TO UNLOCK REWARDS")
                .font(.system(size: 9, weight: .heavy, design: .rounded))
                .foregroundStyle(reduceMotion ? BrandColors.mistNeutral : BrandColors.ivory.opacity(0.86))
        }
        .accessibilityHidden(true)
    }
}

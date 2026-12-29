import SwiftUI

// MARK: - 1. Opportunity Cost Fork Paths (`lesson.opportunity_cost`)

struct ForkPathsVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.36, staticPhase: 1.0, isPingPong: true) { phase in
                let p = reduceMotion ? 1.0 : phase

                VStack(spacing: 6) {
                    ReelBranchForkDiagram(
                        originText: "₹1,500",
                        upperText: "GROW BUFFER",
                        upperColor: BrandColors.positiveGreen,
                        lowerText: "SPEND NOW",
                        lowerColor: BrandColors.riskCoral,
                        progress: p
                    )

                    Text("CHOOSE ONE · FORFEIT THE OTHER")
                        .font(.system(size: 8.5, weight: .bold, design: .rounded))
                        .foregroundStyle(BrandColors.mistNeutral)
                }
            }
        }
    }
}

// MARK: - 2. Domino Delayed Ripples (`lesson.delayed_consequences`)

struct DominoRipplesVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let nodes: [ReelStepNode] = [
        ReelStepNode(label: "TODAY", icon: "1.circle.fill", color: BrandColors.gold),
        ReelStepNode(label: "WEEK 4", icon: "waveform.path.ecg", color: BrandColors.informationalBlue),
        ReelStepNode(label: "YEAR 1", icon: "sparkles", color: BrandColors.positiveGreen)
    ]

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.34, staticPhase: 1.0, isPingPong: true) { phase in
                let p = reduceMotion ? 1.0 : phase

                VStack(spacing: 14) {
                    ZStack {
                        ForEach(0..<3, id: \.self) { ring in
                            let ringPhase = reduceMotion
                                ? Double(ring) * 0.33
                                : (p + Double(ring) * 0.33).truncatingRemainder(dividingBy: 1.0)
                            Circle()
                                .stroke(BrandColors.gold.opacity((1.0 - ringPhase) * 0.45), lineWidth: 2)
                                .frame(width: 40 + CGFloat(ringPhase) * 76, height: 40 + CGFloat(ringPhase) * 76)
                        }

                        ReelStepTimelineTrack(
                            nodes: Self.nodes,
                            progress: p,
                            connectorColor: BrandColors.gold
                        )
                    }
                    .frame(height: 118)

                    ReelMetricPill(
                        value: "SMALL CHOICES COMPOUND",
                        systemImage: "arrow.forward.circle.fill",
                        accentColor: BrandColors.gold
                    )
                }
                .padding(8)
            }
        }
    }
}

// MARK: - 3. Trade-Off Balance Scale (`concept.opportunity_cost`)

struct TradeoffBalanceScaleVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.38, staticPhase: 1.0, isPingPong: true) { phase in
                let p = reduceMotion ? 1.0 : phase

                VStack(spacing: 10) {
                    ReelMetricPill(
                        title: "TRADE-OFF",
                        value: "₹1,500",
                        systemImage: "scalemass.fill",
                        accentColor: BrandColors.gold
                    )

                    ReelBalanceScaleView(
                        leftTitle: "Accessory",
                        leftIcon: "bag.fill",
                        leftColor: BrandColors.riskCoral,
                        rightTitle: "Reserve",
                        rightIcon: "shield.fill",
                        rightColor: BrandColors.positiveGreen,
                        tiltDegrees: -9,
                        progress: p
                    )

                    Text("EVERY RUPEE HAS A NEXT-BEST USE")
                        .font(.system(size: 8.5, weight: .bold, design: .rounded))
                        .foregroundStyle(BrandColors.mistNeutral)
                }
                .padding(8)
            }
        }
    }
}

// MARK: - 4. Net Worth Balance Ledger (`concept.net_worth`)

struct NetWorthLedgerVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.36, staticPhase: 1.0, isPingPong: true) { phase in
                let p = reduceMotion ? 1.0 : phase
                let lanes: [ReelBarDatum] = [
                    ReelBarDatum(label: "Assets (Cash + Sav)", fraction: 0.92, valueText: "₹10,000", color: BrandColors.positiveGreen),
                    ReelBarDatum(label: "Liabilities (Debt)", fraction: 0.22, valueText: "-₹1,500", color: BrandColors.riskCoral),
                    ReelBarDatum(label: "Net Worth", fraction: 0.75, valueText: "₹8,500", color: BrandColors.gold, isHighlighted: true)
                ]

                VStack(spacing: 10) {
                    HStack {
                        ReelMetricPill(value: "ASSETS − DEBT", accentColor: BrandColors.gold)
                        Spacer()
                        Text("LEDGER")
                            .font(.system(size: 9, weight: .black, design: .rounded))
                            .tracking(1.0)
                            .foregroundStyle(BrandColors.positiveGreen)
                    }

                    ReelHorizontalLaneGroup(lanes: lanes, progress: p, barHeight: 11)
                        .padding(10)
                        .background(BrandColors.navyElevated.opacity(0.92))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(BrandColors.gold.opacity(0.4), lineWidth: 1)
                        )
                }
                .padding(8)
            }
        }
    }
}

// MARK: - Story 1: The First ₹10,000 (`story.first_ten_thousand`)

struct StoryFirstTenThousandVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.34, staticPhase: 1.0, isPingPong: true) { phase in
                let p = reduceMotion ? 1.0 : phase

                VStack(spacing: 10) {
                    ReelAnimatedCounterLabel(
                        fromValue: 0,
                        toValue: 10_000,
                        progress: p,
                        accentColor: BrandColors.gold,
                        caption: "MONTHLY BUDGET"
                    )

                    ReelBranchForkDiagram(
                        originText: "₹1,500",
                        upperText: "RESERVE",
                        upperColor: BrandColors.positiveGreen,
                        lowerText: "SALE DEAL",
                        lowerColor: BrandColors.riskCoral,
                        progress: p
                    )
                    .scaleEffect(0.84)
                    .frame(height: 124)
                }
                .padding(6)
            }
        }
    }
}

// MARK: - Story 2: The Urgent Reward Text (`story.urgent_reward`)

struct StoryUrgentRewardVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.40, staticPhase: 0.85, isPingPong: true) { phase in
                let p = reduceMotion ? 1.0 : phase

                ZStack {
                    VStack(spacing: 10) {
                        ReelAlertMockupCard(
                            headerLabel: "URGENT REWARD",
                            senderText: "10:00 TIMER · UNVERIFIED",
                            headline: "Claim ₹5,000 Bonus Now",
                            detailText: "Pay ₹500 verification fee",
                            badgeText: "10M LEFT",
                            accentColor: BrandColors.riskCoral
                        )

                        ReelMetricPill(
                            value: "VERIFY & BLOCK · REPORT 1930",
                            systemImage: "shield.checkmark.fill",
                            accentColor: BrandColors.positiveGreen
                        )
                    }

                    ReelScannerBeamOverlay(
                        isVerticalSweep: true,
                        beamColor: BrandColors.riskCoral,
                        progress: p
                    )
                    .frame(width: 212, height: 96)
                    .offset(y: -16)
                }
                .padding(6)
            }
        }
    }
}

// MARK: - Story 3: The Compounding Crossroads (`story.compounding_crossroads`)

struct StoryCompoundingCrossroadsVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let compoundCurve: [CGPoint] = [
        CGPoint(x: 0.05, y: 0.18),
        CGPoint(x: 0.35, y: 0.34),
        CGPoint(x: 0.68, y: 0.60),
        CGPoint(x: 0.95, y: 0.92)
    ]

    private static let idleCashCurve: [CGPoint] = [
        CGPoint(x: 0.05, y: 0.32),
        CGPoint(x: 0.45, y: 0.27),
        CGPoint(x: 0.95, y: 0.18)
    ]

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.34, staticPhase: 1.0, isPingPong: true) { phase in
                let p = reduceMotion ? 1.0 : phase

                VStack(spacing: 8) {
                    HStack {
                        ReelMetricPill(value: "COMMIT ₹1K", accentColor: BrandColors.positiveGreen)
                        Spacer()
                        ReelMetricPill(value: "IDLE CASH", accentColor: BrandColors.riskCoral)
                    }

                    ReelDualCurveChart(
                        primaryPoints: Self.compoundCurve,
                        secondaryPoints: Self.idleCashCurve,
                        primaryColor: BrandColors.positiveGreen,
                        secondaryColor: BrandColors.riskCoral,
                        secondaryDashed: true,
                        fillDivergence: true,
                        progress: p
                    )
                    .frame(height: 126)

                    Text("COMPOUNDING VS INFLATION DRAG")
                        .font(.system(size: 8.5, weight: .bold, design: .rounded))
                        .foregroundStyle(BrandColors.mistNeutral)
                }
                .padding(10)
            }
        }
    }
}

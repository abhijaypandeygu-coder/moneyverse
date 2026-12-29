import SwiftUI

// MARK: - 1. Phishing Radar (`lesson.phishing_indicators`)

struct PhishingRadarVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.28, staticPhase: 0.65, isPingPong: false) { phase in
                let angle = reduceMotion ? 32.0 : phase * 360.0
                let blipActive = reduceMotion || sin(phase * .pi * 4) > 0

                ZStack {
                    ForEach(0..<3, id: \.self) { ring in
                        Circle()
                            .stroke(BrandColors.riskCoral.opacity(0.28 - Double(ring) * 0.06), lineWidth: 1.5)
                            .frame(width: CGFloat(78 + ring * 52), height: CGFloat(78 + ring * 52))
                    }

                    Circle()
                        .trim(from: 0, to: 0.24)
                        .stroke(
                            LinearGradient(colors: [BrandColors.gold, .clear], startPoint: .leading, endPoint: .trailing),
                            style: StrokeStyle(lineWidth: 5, lineCap: .round)
                        )
                        .frame(width: 178, height: 178)
                        .rotationEffect(.degrees(angle))

                    Circle()
                        .fill(BrandColors.riskCoral)
                        .frame(width: 12, height: 12)
                        .shadow(color: BrandColors.riskCoral, radius: 8)
                        .offset(x: 54, y: -38)
                        .opacity(blipActive ? 1.0 : 0.35)
                        .scaleEffect(blipActive ? 1.15 : 0.85)

                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 38, weight: .bold))
                        .foregroundStyle(BrandColors.gold)

                    ReelMetricPill(
                        title: "ALERT",
                        value: "2H THREAT",
                        systemImage: "link.badge.plus",
                        accentColor: BrandColors.riskCoral
                    )
                    .offset(y: 80)
                }
            }
        }
    }
}

// MARK: - 2. UPI PIN Direction (`lesson.upi_safety`)

struct UpiPinDirectionVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.38, staticPhase: 0.85, isPingPong: true) { phase in
                let p = reduceMotion ? 1.0 : phase

                VStack(spacing: 12) {
                    HStack(spacing: 10) {
                        VStack(spacing: 4) {
                            Image(systemName: "lock.shield.fill")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundStyle(BrandColors.gold)
                            Text("UPI PIN")
                                .font(.system(size: 9, weight: .black, design: .rounded))
                                .foregroundStyle(BrandColors.ivory)
                        }
                        .padding(10)
                        .background(BrandColors.navyElevated)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(BrandColors.gold.opacity(0.6), lineWidth: 1.4)
                        )

                        VStack(spacing: 4) {
                            Image(systemName: "arrow.right")
                                .font(.system(size: 20, weight: .black))
                                .foregroundStyle(BrandColors.riskCoral)
                                .offset(x: reduceMotion ? 0 : CGFloat((p - 0.5) * 10))
                            Text("₹ OUT ONLY")
                                .font(.system(size: 9, weight: .black, design: .rounded))
                                .foregroundStyle(BrandColors.riskCoral)
                        }

                        VStack(spacing: 3) {
                            Text("••••")
                                .font(.system(size: 16, weight: .black, design: .monospaced))
                                .foregroundStyle(BrandColors.riskCoral)
                            Text("PIN = SEND")
                                .font(.system(size: 8.5, weight: .heavy, design: .rounded))
                                .foregroundStyle(BrandColors.ivory)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(BrandColors.riskCoral.opacity(0.16))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(BrandColors.riskCoral.opacity(0.75), lineWidth: 1.4)
                        )
                    }

                    ReelMetricPill(
                        value: "NO PIN TO RECEIVE",
                        systemImage: "checkmark.shield.fill",
                        accentColor: BrandColors.positiveGreen,
                        isFilled: true
                    )
                }
                .padding(8)
            }
        }
    }
}

// MARK: - 3. Independent Verification Orbit (`lesson.independent_verification`)

struct VerificationOrbitVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.25, staticPhase: 0.7, isPingPong: false) { phase in
                let angle = reduceMotion ? 0.0 : phase * 360.0

                VStack(spacing: 10) {
                    ZStack {
                        // Outer trusted verification orbit
                        Circle()
                            .stroke(BrandColors.positiveGreen.opacity(0.5), lineWidth: 2)
                            .frame(width: 138, height: 138)

                        Circle()
                            .fill(BrandColors.positiveGreen)
                            .frame(width: 10, height: 10)
                            .offset(y: -69)
                            .rotationEffect(.degrees(angle))

                        // Unverified coral node offset
                        VStack(spacing: 2) {
                            Image(systemName: "questionmark.circle.fill")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(BrandColors.riskCoral)
                            Text("UNVERIFIED")
                                .font(.system(size: 7.5, weight: .bold, design: .rounded))
                                .foregroundStyle(BrandColors.riskCoral)
                        }
                        .padding(6)
                        .background(BrandColors.navyElevated)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(BrandColors.riskCoral, style: StrokeStyle(lineWidth: 1.2, dash: [4, 3]))
                        )
                        .offset(x: -54, y: -42)

                        // Center saved contact call seal
                        VStack(spacing: 4) {
                            Image(systemName: "phone.badge.checkmark.fill")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundStyle(BrandColors.positiveGreen)
                            Text("SAVED #")
                                .font(.system(size: 9.5, weight: .black, design: .rounded))
                                .foregroundStyle(BrandColors.ivory)
                        }
                    }
                    .frame(height: 152)

                    ReelMetricPill(
                        value: "CALL SAVED CONTACT",
                        systemImage: "person.crop.circle.badge.checkmark",
                        accentColor: BrandColors.positiveGreen
                    )
                }
            }
        }
    }
}

// MARK: - 4. Hooked Phishing Envelope (`concept.phishing`)

struct HookedEnvelopeVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.42, staticPhase: 0.6, isPingPong: true) { phase in
                let hookOffset = reduceMotion ? 0.0 : (phase - 0.5) * 10.0

                ZStack {
                    VStack(spacing: 8) {
                        ReelAlertMockupCard(
                            headerLabel: "SMS / SMISHING",
                            senderText: "From: +91-98XXX-ALERT",
                            headline: "Verify now or lose access",
                            detailText: "http://bank-verify-login.xyz",
                            badgeText: "FAKE LINK",
                            accentColor: BrandColors.riskCoral
                        )

                        HStack(spacing: 6) {
                            ReelRedFlagChip(icon: "globe", text: "HTTP://", accentColor: BrandColors.riskCoral)
                            ReelRedFlagChip(icon: "timer", text: "RUSHED", accentColor: BrandColors.gold)
                        }
                    }

                    // Phishing hook icon descending onto the URL
                    Image(systemName: "paperclip")
                        .font(.system(size: 28, weight: .black))
                        .foregroundStyle(BrandColors.riskCoral)
                        .rotationEffect(.degrees(135))
                        .shadow(color: BrandColors.riskCoral.opacity(0.7), radius: 6)
                        .offset(x: 78, y: -52 + CGFloat(hookOffset))
                }
                .padding(6)
            }
        }
    }
}

// MARK: - 5. Mask Spoof Reveal (`concept.impersonation`)

struct MaskSpoofRevealVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.34, staticPhase: 0.9, isPingPong: true) { phase in
                let slide = reduceMotion ? 38.0 : 42.0 * phase

                VStack(spacing: 12) {
                    ZStack {
                        // Underlying spoofed identity
                        VStack(spacing: 5) {
                            Image(systemName: "person.fill.xmark")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundStyle(BrandColors.riskCoral)
                            Text("SPOOFED ID")
                                .font(.system(size: 10, weight: .black, design: .rounded))
                                .foregroundStyle(BrandColors.riskCoral)
                        }
                        .frame(width: 112, height: 96)
                        .background(BrandColors.riskCoral.opacity(0.14))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(BrandColors.riskCoral, style: StrokeStyle(lineWidth: 1.8, dash: [5, 4]))
                        )
                        .offset(x: -CGFloat(slide * 0.55))

                        // Friendly mask sliding aside
                        VStack(spacing: 5) {
                            Image(systemName: "theatermasks.fill")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundStyle(BrandColors.gold)
                            Text("\"SUPPORT\"")
                                .font(.system(size: 9.5, weight: .black, design: .rounded))
                                .foregroundStyle(BrandColors.ivory)
                        }
                        .frame(width: 104, height: 92)
                        .background(BrandColors.navyElevated)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(BrandColors.gold.opacity(0.7), lineWidth: 1.4)
                        )
                        .offset(x: CGFloat(slide))
                    }
                    .frame(height: 112)

                    ReelRedFlagChip(
                        icon: "person.wave.2.fill",
                        text: "DISPLAY NAMES CAN BE SPOOFED",
                        accentColor: BrandColors.riskCoral
                    )
                }
            }
        }
    }
}

// MARK: - 6. Emotion Trigger Dial (`concept.social_engineering`)

struct EmotionTriggerDialVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.30, staticPhase: 0.5, isPingPong: false) { phase in
                let needleAngle = reduceMotion ? 45.0 : phase * 360.0

                ZStack {
                    // 4 quadrant pills
                    VStack(spacing: 74) {
                        HStack(spacing: 56) {
                            triggerTag("FEAR", color: BrandColors.riskCoral)
                            triggerTag("URGENCY", color: BrandColors.gold)
                        }
                        HStack(spacing: 56) {
                            triggerTag("GREED", color: BrandColors.riskCoral)
                            triggerTag("TRUST", color: BrandColors.informationalBlue)
                        }
                    }

                    Circle()
                        .stroke(BrandColors.riskCoral.opacity(0.35), lineWidth: 2)
                        .frame(width: 122, height: 122)

                    // Sweeping emotion pointer
                    Capsule()
                        .fill(BrandColors.riskCoral)
                        .frame(width: 3, height: 48)
                        .offset(y: -24)
                        .rotationEffect(.degrees(needleAngle))

                    // PAUSE center shield
                    VStack(spacing: 2) {
                        Image(systemName: "pause.circle.fill")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundStyle(BrandColors.positiveGreen)
                        Text("PAUSE")
                            .font(.system(size: 9, weight: .black, design: .rounded))
                            .foregroundStyle(BrandColors.ivory)
                    }
                    .padding(10)
                    .background(BrandColors.navy)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(BrandColors.positiveGreen, lineWidth: 2))
                }
            }
        }
    }

    private func triggerTag(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: 9, weight: .black, design: .rounded))
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.16))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(color.opacity(0.55), lineWidth: 1))
    }
}

// MARK: - 7. UPI Gatekeeper Arch (`concept.upi`)

struct UpiGatekeeperArchVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.4, staticPhase: 0.8, isPingPong: true) { phase in
                let p = reduceMotion ? 1.0 : phase

                VStack(spacing: 10) {
                    Text("UPI AUTHORISATION")
                        .font(.system(size: 9.5, weight: .black, design: .rounded))
                        .tracking(1.0)
                        .foregroundStyle(BrandColors.gold)

                    HStack(spacing: 12) {
                        // Free incoming lane
                        VStack(spacing: 6) {
                            Image(systemName: "arrow.down.circle.fill")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundStyle(BrandColors.positiveGreen)
                            Text("CREDIT IN")
                                .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                                .foregroundStyle(BrandColors.ivory)
                            Text("NO PIN")
                                .font(.system(size: 9, weight: .black, design: .rounded))
                                .foregroundStyle(BrandColors.navy)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(BrandColors.positiveGreen)
                                .clipShape(Capsule())
                        }
                        .frame(width: 96, height: 112)
                        .background(BrandColors.positiveGreen.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(BrandColors.positiveGreen.opacity(0.7), lineWidth: 1.5)
                        )

                        // PIN-gated outgoing lane
                        VStack(spacing: 6) {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundStyle(BrandColors.riskCoral)
                                .scaleEffect(reduceMotion ? 1.0 : (0.94 + 0.1 * p))
                            Text("DEBIT OUT")
                                .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                                .foregroundStyle(BrandColors.ivory)
                            Text("PIN GATE")
                                .font(.system(size: 9, weight: .black, design: .rounded))
                                .foregroundStyle(BrandColors.navy)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(BrandColors.riskCoral)
                                .clipShape(Capsule())
                        }
                        .frame(width: 96, height: 112)
                        .background(BrandColors.riskCoral.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(BrandColors.riskCoral.opacity(0.7), lineWidth: 1.5)
                        )
                    }

                    Text("PIN ONLY APPROVES OUTGOING MONEY")
                        .font(.system(size: 8.5, weight: .bold, design: .rounded))
                        .foregroundStyle(BrandColors.mistNeutral)
                }
                .padding(8)
            }
        }
    }
}

// MARK: - 8. Advance-Fee Trap (`concept.fraudulent_payment_request`)

struct AdvanceFeeTrapVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.36, staticPhase: 0.85, isPingPong: true) { phase in
                let p = reduceMotion ? 0.85 : phase

                VStack(spacing: 12) {
                    HStack(spacing: 10) {
                        // Real ₹1,000 fee leaving
                        VStack(spacing: 4) {
                            Image(systemName: "indianrupeesign.circle.fill")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundStyle(BrandColors.riskCoral)
                            Text("-₹1,000")
                                .font(.system(size: 11, weight: .black, design: .rounded))
                                .monospacedDigit()
                                .foregroundStyle(BrandColors.riskCoral)
                            Text("REAL FEE")
                                .font(.system(size: 8, weight: .bold, design: .rounded))
                                .foregroundStyle(BrandColors.mistNeutral)
                        }
                        .frame(width: 78, height: 86)
                        .background(BrandColors.navyElevated)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(BrandColors.riskCoral, lineWidth: 1.3))

                        Image(systemName: "arrow.right")
                            .font(.system(size: 16, weight: .black))
                            .foregroundStyle(BrandColors.gold)
                            .offset(x: reduceMotion ? 0 : CGFloat((p - 0.5) * 10))

                        // Mirage locked ₹50,000 reward
                        ZStack {
                            VStack(spacing: 4) {
                                Image(systemName: "gift.fill")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundStyle(BrandColors.gold.opacity(0.65))
                                Text("₹50,000")
                                    .font(.system(size: 11, weight: .black, design: .rounded))
                                    .monospacedDigit()
                                    .foregroundStyle(BrandColors.gold.opacity(0.8))
                                Text("LOCKED MIRAGE")
                                    .font(.system(size: 7.5, weight: .bold, design: .rounded))
                                    .foregroundStyle(BrandColors.mistTertiary)
                            }
                            .frame(width: 84, height: 86)
                            .background(BrandColors.gold.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(BrandColors.gold.opacity(0.55), style: StrokeStyle(lineWidth: 1.3, dash: [5, 4]))
                            )

                            ReelStampOverlay(text: "FAKE", accentColor: BrandColors.riskCoral, angleDegrees: -12)
                                .offset(y: -26)
                        }
                    }

                    ReelMetricPill(
                        value: "ZERO UPFRONT FEES FOR REFUNDS",
                        systemImage: "xmark.octagon.fill",
                        accentColor: BrandColors.riskCoral
                    )
                }
                .padding(8)
            }
        }
    }
}

// MARK: - 9. OTP Cryptographic Vault (`concept.otp`)

struct OtpVaultDigitsVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.42, staticPhase: 1.0, isPingPong: false) { phase in
                let activeDot = reduceMotion ? 5 : Int(phase * 6) % 6

                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .stroke(BrandColors.riskCoral.opacity(0.55), style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
                            .frame(width: 150, height: 150)

                        VStack(spacing: 8) {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundStyle(BrandColors.gold)

                            HStack(spacing: 6) {
                                ForEach(0..<6, id: \.self) { idx in
                                    Circle()
                                        .fill(idx == activeDot && !reduceMotion ? BrandColors.gold : BrandColors.ivory)
                                        .frame(width: 9, height: 9)
                                }
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(BrandColors.navyElevated)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(BrandColors.gold.opacity(0.7), lineWidth: 1.2))

                            Text("PRIVATE KEY")
                                .font(.system(size: 9, weight: .black, design: .rounded))
                                .foregroundStyle(BrandColors.ivory)
                        }
                    }
                    .frame(height: 154)

                    ReelMetricPill(
                        value: "NEVER SHARE OTP",
                        systemImage: "hand.raised.fill",
                        accentColor: BrandColors.riskCoral,
                        isFilled: true
                    )
                }
            }
        }
    }
}

// MARK: - 10. Fake KYC Alert Mockup (`scam.kyc_phishing`)

struct KycAlertMockupVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.45, staticPhase: 0.55, isPingPong: true) { phase in
                VStack(spacing: 10) {
                    ZStack {
                        ReelAlertMockupCard(
                            headerLabel: "KYC ALERT",
                            senderText: "From: +91-70XXX-KYC99",
                            headline: "KYC EXPIRED · BLOCK IN 2H",
                            detailText: "http://kyc-update-now.in",
                            badgeText: "2H TRAP",
                            accentColor: BrandColors.riskCoral
                        )

                        ReelScannerBeamOverlay(
                            isVerticalSweep: true,
                            beamColor: BrandColors.riskCoral,
                            progress: reduceMotion ? 0.55 : phase
                        )
                        .frame(width: 212, height: 96)
                    }

                    HStack(spacing: 6) {
                        ReelRedFlagChip(icon: "clock.badge.exclamationmark", text: "2H FEAR", accentColor: BrandColors.riskCoral)
                        ReelRedFlagChip(icon: "person.badge.minus", text: "PERSONAL #", accentColor: BrandColors.gold)
                    }
                }
                .padding(6)
            }
        }
    }
}

// MARK: - 11. UPI Refund Alert Mockup (`scam.upi_collect`)

struct UpiRefundAlertMockupVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.40, staticPhase: 1.0, isPingPong: true) { phase in
                let stampScale = reduceMotion ? 1.0 : (0.94 + 0.08 * phase)

                ZStack {
                    VStack(spacing: 10) {
                        ReelAlertMockupCard(
                            headerLabel: "UPI COLLECT",
                            senderText: "Handle: cashback-desk@upi",
                            headline: "Approve ₹2,400 'Refund'?",
                            detailText: "Enter UPI PIN to proceed",
                            badgeText: "COLLECT",
                            accentColor: BrandColors.gold
                        )

                        ReelRedFlagChip(
                            icon: "exclamationmark.shield.fill",
                            text: "NO MATCHING ORDER",
                            accentColor: BrandColors.riskCoral
                        )
                    }

                    ReelStampOverlay(text: "PIN = DEBIT", accentColor: BrandColors.riskCoral, angleDegrees: -8)
                        .scaleEffect(stampScale)
                        .offset(x: 34, y: 14)
                }
                .padding(6)
            }
        }
    }
}

// MARK: - 12. Guaranteed Returns Mockup (`scam.advance_fee_investment`)

struct GuaranteedReturnsMockupVector: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReelStageCanvas {
            ReelPulsePhaseView(speed: 0.42, staticPhase: 0.75, isPingPong: true) { phase in
                let p = reduceMotion ? 1.0 : phase

                ZStack {
                    VStack(spacing: 10) {
                        ReelAlertMockupCard(
                            headerLabel: "SPONSORED AD",
                            senderText: "00:14:59 COUNTDOWN",
                            headline: "100% RISK-FREE · 35%/MO",
                            detailText: "Deposit ₹1,000 fee to unlock",
                            badgeText: "SCAM AD",
                            accentColor: BrandColors.riskCoral,
                            isStruckThrough: true
                        )

                        HStack(spacing: 6) {
                            ReelRedFlagChip(icon: "chart.line.uptrend.xyaxis", text: "GUARANTEED", accentColor: BrandColors.riskCoral)
                            ReelRedFlagChip(icon: "phone.fill", text: "1930", accentColor: BrandColors.positiveGreen)
                        }
                    }

                    ReelStampOverlay(text: "TRAP", accentColor: BrandColors.riskCoral, angleDegrees: 9)
                        .scaleEffect(reduceMotion ? 1.0 : (0.94 + 0.08 * p))
                        .offset(x: 62, y: -12)
                }
                .padding(6)
            }
        }
    }
}

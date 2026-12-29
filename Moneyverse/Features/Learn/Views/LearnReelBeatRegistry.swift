import SwiftUI

// MARK: - Topic Visual Style Category

/// High-level Finance-Creator visual storytelling style assigned deterministically per LEARN Reel.
public enum ReelVisualStyleCategory: String, CaseIterable, Sendable, Equatable, Hashable {
    case dataChart
    case scamAlert
    case branchingComparison

    /// Deterministically resolves the visual storytelling category for any LEARN Reel ID.
    public static func styleCategory(for id: String) -> ReelVisualStyleCategory {
        LearnReelBeatRegistry.styleCategory(for: id)
    }

    public var primaryAccentColor: Color {
        switch self {
        case .dataChart: return BrandColors.positiveGreen
        case .scamAlert: return BrandColors.riskCoral
        case .branchingComparison: return BrandColors.gold
        }
    }

    public var secondaryAccentColor: Color {
        switch self {
        case .dataChart: return BrandColors.gold
        case .scamAlert: return BrandColors.gold
        case .branchingComparison: return BrandColors.positiveGreen
        }
    }
}

// MARK: - Scene 2 (Example) Beat Registry — 24 Unique Cases

/// Dedicated Scene 2 (Example) visual beat for each of the 24 LEARN Reels.
public enum ReelExampleBeatKind: String, CaseIterable, Sendable, Hashable {
    // Lessons (7)
    case phishingSmsExample
    case upiCollectTrapExample
    case savedContactCheckExample
    case compoundVsSimpleExample
    case inflationRateGapExample
    case fifteenHundredSplitExample
    case crossWorldRippleExample

    // Financial Concepts (14)
    case accessoryBufferDrainExample
    case urgentRepairCashExample
    case earlyVsLateStartExample
    case tenKStepStackExample
    case basketPriceFlipExample
    case nominalVsRealBarExample
    case fourVsSixTugExample
    case assetShiftSteadyExample
    case lookalikeUrlSmsExample
    case newNumberColleagueExample
    case thirtyMinCountdownExample
    case cashbackCollectCardExample
    case unlockFeeLossExample
    case cancelDebitOtpExample

    // Scam Alerts (3)
    case kycThreeFlagScanExample
    case noPriorOrderCheckExample
    case escalatingFeeLadderExample

    /// Deterministically maps each LEARN Reel ID to its unique Scene 2 Example visual beat.
    public static func resolve(id: String) -> ReelExampleBeatKind {
        switch id {
        // Lessons
        case "lesson.phishing_indicators": return .phishingSmsExample
        case "lesson.upi_safety": return .upiCollectTrapExample
        case "lesson.independent_verification": return .savedContactCheckExample
        case "lesson.compound_interest": return .compoundVsSimpleExample
        case "lesson.inflation_purchasing_power": return .inflationRateGapExample
        case "lesson.opportunity_cost": return .fifteenHundredSplitExample
        case "lesson.delayed_consequences": return .crossWorldRippleExample

        // Financial Concepts
        case "concept.opportunity_cost": return .accessoryBufferDrainExample
        case "concept.liquidity": return .urgentRepairCashExample
        case "concept.time_value": return .earlyVsLateStartExample
        case "concept.compound_interest": return .tenKStepStackExample
        case "concept.inflation": return .basketPriceFlipExample
        case "concept.purchasing_power": return .nominalVsRealBarExample
        case "concept.real_return": return .fourVsSixTugExample
        case "concept.net_worth": return .assetShiftSteadyExample
        case "concept.phishing": return .lookalikeUrlSmsExample
        case "concept.impersonation": return .newNumberColleagueExample
        case "concept.social_engineering": return .thirtyMinCountdownExample
        case "concept.upi": return .cashbackCollectCardExample
        case "concept.fraudulent_payment_request": return .unlockFeeLossExample
        case "concept.otp": return .cancelDebitOtpExample

        // Scam Alerts
        case "scam.kyc_phishing": return .kycThreeFlagScanExample
        case "scam.upi_collect": return .noPriorOrderCheckExample
        case "scam.advance_fee_investment": return .escalatingFeeLadderExample

        default:
            return .compoundVsSimpleExample
        }
    }

    public var styleCategory: ReelVisualStyleCategory {
        switch self {
        case .compoundVsSimpleExample,
             .inflationRateGapExample,
             .urgentRepairCashExample,
             .earlyVsLateStartExample,
             .tenKStepStackExample,
             .basketPriceFlipExample,
             .nominalVsRealBarExample,
             .fourVsSixTugExample:
            return .dataChart

        case .phishingSmsExample,
             .upiCollectTrapExample,
             .savedContactCheckExample,
             .lookalikeUrlSmsExample,
             .newNumberColleagueExample,
             .thirtyMinCountdownExample,
             .cashbackCollectCardExample,
             .unlockFeeLossExample,
             .cancelDebitOtpExample,
             .kycThreeFlagScanExample,
             .noPriorOrderCheckExample,
             .escalatingFeeLadderExample:
            return .scamAlert

        case .fifteenHundredSplitExample,
             .crossWorldRippleExample,
             .accessoryBufferDrainExample,
             .assetShiftSteadyExample:
            return .branchingComparison
        }
    }

    public var accentColor: Color {
        styleCategory.primaryAccentColor
    }
}

// MARK: - Scene 3 (Rule) Beat Registry — 24 Unique Cases

/// Dedicated Scene 3 (Rule / Key Takeaway) visual beat for each of the 24 LEARN Reels.
public enum ReelRuleBeatKind: String, CaseIterable, Sendable, Hashable {
    // Lessons (7)
    case pauseOfficialAppRule
    case noPinReceive1930Rule
    case threeStepVerifyRule
    case timeHorizonCurveRule
    case clearInflationHurdleRule
    case compareTwoPathsRule
    case nextStepHorizonRule

    // Financial Concepts (14)
    case askWhatElseRule
    case liquidBufferLayerRule
    case startDayOneRule
    case compoundCompassRule
    case inflationAdjustedGoalRule
    case todaysRupeeRulerRule
    case positiveRealTargetRule
    case netWorthPlusLiquidityRule
    case httpsOfficialCheckRule
    case savedContactsRouteRule
    case coolDownRingRule
    case pinOutboundShieldRule
    case zeroUpfrontFeeRule
    case bankNeverAsksOtpRule

    // Scam Alerts (3)
    case blockAndOfficialAppRule
    case declineBlockCollectRule
    case verifyRegulator1930Rule

    /// Deterministically maps each LEARN Reel ID to its unique Scene 3 Rule visual beat.
    public static func resolve(id: String) -> ReelRuleBeatKind {
        switch id {
        // Lessons
        case "lesson.phishing_indicators": return .pauseOfficialAppRule
        case "lesson.upi_safety": return .noPinReceive1930Rule
        case "lesson.independent_verification": return .threeStepVerifyRule
        case "lesson.compound_interest": return .timeHorizonCurveRule
        case "lesson.inflation_purchasing_power": return .clearInflationHurdleRule
        case "lesson.opportunity_cost": return .compareTwoPathsRule
        case "lesson.delayed_consequences": return .nextStepHorizonRule

        // Financial Concepts
        case "concept.opportunity_cost": return .askWhatElseRule
        case "concept.liquidity": return .liquidBufferLayerRule
        case "concept.time_value": return .startDayOneRule
        case "concept.compound_interest": return .compoundCompassRule
        case "concept.inflation": return .inflationAdjustedGoalRule
        case "concept.purchasing_power": return .todaysRupeeRulerRule
        case "concept.real_return": return .positiveRealTargetRule
        case "concept.net_worth": return .netWorthPlusLiquidityRule
        case "concept.phishing": return .httpsOfficialCheckRule
        case "concept.impersonation": return .savedContactsRouteRule
        case "concept.social_engineering": return .coolDownRingRule
        case "concept.upi": return .pinOutboundShieldRule
        case "concept.fraudulent_payment_request": return .zeroUpfrontFeeRule
        case "concept.otp": return .bankNeverAsksOtpRule

        // Scam Alerts
        case "scam.kyc_phishing": return .blockAndOfficialAppRule
        case "scam.upi_collect": return .declineBlockCollectRule
        case "scam.advance_fee_investment": return .verifyRegulator1930Rule

        default:
            return .timeHorizonCurveRule
        }
    }

    public var styleCategory: ReelVisualStyleCategory {
        switch self {
        case .timeHorizonCurveRule,
             .clearInflationHurdleRule,
             .liquidBufferLayerRule,
             .startDayOneRule,
             .compoundCompassRule,
             .inflationAdjustedGoalRule,
             .todaysRupeeRulerRule,
             .positiveRealTargetRule:
            return .dataChart

        case .pauseOfficialAppRule,
             .noPinReceive1930Rule,
             .threeStepVerifyRule,
             .httpsOfficialCheckRule,
             .savedContactsRouteRule,
             .coolDownRingRule,
             .pinOutboundShieldRule,
             .zeroUpfrontFeeRule,
             .bankNeverAsksOtpRule,
             .blockAndOfficialAppRule,
             .declineBlockCollectRule,
             .verifyRegulator1930Rule:
            return .scamAlert

        case .compareTwoPathsRule,
             .nextStepHorizonRule,
             .askWhatElseRule,
             .netWorthPlusLiquidityRule:
            return .branchingComparison
        }
    }

    public var accentColor: Color {
        switch styleCategory {
        case .dataChart: return BrandColors.positiveGreen
        case .scamAlert: return BrandColors.positiveGreen
        case .branchingComparison: return BrandColors.gold
        }
    }
}

// MARK: - Unified LEARN Reel Beat Registry Namespace

/// Central deterministic registry resolving style categories and Scene 2 / Scene 3 beats for LEARN Reels.
public enum LearnReelBeatRegistry: Sendable {
    public static func styleCategory(for id: String) -> ReelVisualStyleCategory {
        switch id {
        // Growth & Finance -> dataChart (8)
        case "lesson.compound_interest",
             "lesson.inflation_purchasing_power",
             "concept.liquidity",
             "concept.time_value",
             "concept.compound_interest",
             "concept.inflation",
             "concept.purchasing_power",
             "concept.real_return":
            return .dataChart

        // Safety & Scam Alerts -> scamAlert (12)
        case "lesson.phishing_indicators",
             "lesson.upi_safety",
             "lesson.independent_verification",
             "concept.phishing",
             "concept.impersonation",
             "concept.social_engineering",
             "concept.upi",
             "concept.fraudulent_payment_request",
             "concept.otp",
             "scam.kyc_phishing",
             "scam.upi_collect",
             "scam.advance_fee_investment":
            return .scamAlert

        // Choice & Ripple -> branchingComparison (4)
        case "lesson.opportunity_cost",
             "lesson.delayed_consequences",
             "concept.opportunity_cost",
             "concept.net_worth":
            return .branchingComparison

        default:
            return .dataChart
        }
    }

    public static func exampleBeat(for id: String) -> ReelExampleBeatKind {
        ReelExampleBeatKind.resolve(id: id)
    }

    public static func ruleBeat(for id: String) -> ReelRuleBeatKind {
        ReelRuleBeatKind.resolve(id: id)
    }
}

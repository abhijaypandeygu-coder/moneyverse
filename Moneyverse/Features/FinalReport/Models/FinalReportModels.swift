import Foundation

// MARK: - Section Navigation

/// The six interconnected submodules of the MONEYVERSE Final Financial Report.
public enum ReportSectionTab: Int, CaseIterable, Identifiable, Sendable {
    case balance = 0
    case decisions = 1
    case report = 2
    case insights = 3
    case alternative = 4
    case takeaways = 5

    public var id: Int { rawValue }

    public var title: String {
        switch self {
        case .balance: return "Balance"
        case .decisions: return "Decisions"
        case .report: return "Report"
        case .insights: return "Strengths"
        case .alternative: return "Alternative"
        case .takeaways: return "Takeaways"
        }
    }
}

// MARK: - 12.1 Final Balance

/// Authoritative initial-vs-final balance reconciliation derived from Module 4 `Money` (integer paise).
///
/// Internal transfers between cash and savings are tracked separately so they are
/// never double-counted as new wealth or net inflows/outflows.
public struct FinalBalanceSummary: Codable, Equatable, Sendable {
    public let initialCash: Money
    public let finalCash: Money
    public let cashInflows: Money
    public let cashOutflows: Money

    public let initialSavings: Money
    public let finalSavings: Money
    public let savingsContributions: Money
    public let savingsWithdrawals: Money

    public let initialDebt: Money
    public let finalDebt: Money
    public let debtBorrowed: Money
    public let debtRepaid: Money
    public let debtInterestApplied: Money

    public let internalTransfersToSavings: Money
    public let internalTransfersToCash: Money

    public let hasRecordedHistory: Bool

    public var netCashChange: Money { finalCash - initialCash }
    public var netSavingsChange: Money { finalSavings - initialSavings }
    public var netDebtChange: Money { finalDebt - initialDebt }

    public var initialAssets: Money { initialCash + initialSavings }
    public var finalAssets: Money { finalCash + finalSavings }

    public var initialLiabilities: Money { initialDebt }
    public var finalLiabilities: Money { finalDebt }

    public var initialNetWorth: Money { initialAssets - initialLiabilities }
    public var finalNetWorth: Money { finalAssets - finalLiabilities }
    public var netWorthChange: Money { finalNetWorth - initialNetWorth }

    /// Zero-base safe percentage change for net worth. Returns `nil` when initial net worth is zero.
    public var netWorthChangePercent: Double? {
        guard !initialNetWorth.isZero else { return nil }
        return (Double(netWorthChange.minorUnits) / Double(abs(initialNetWorth.minorUnits))) * 100.0
    }

    /// Zero-base safe percentage change for cash. Returns `nil` when initial cash is zero.
    public var cashChangePercent: Double? {
        guard !initialCash.isZero else { return nil }
        return (Double(netCashChange.minorUnits) / Double(abs(initialCash.minorUnits))) * 100.0
    }

    /// Formatted percentage string avoiding NaN/Inf on zero baselines.
    public static func formattedPercentage(_ value: Double?) -> String {
        guard let value, value.isFinite else { return "N/A (no baseline)" }
        let sign = value > 0 ? "+" : ""
        return String(format: "%@%.1f%%", sign, value)
    }

    public init(
        initialCash: Money,
        finalCash: Money,
        cashInflows: Money,
        cashOutflows: Money,
        initialSavings: Money,
        finalSavings: Money,
        savingsContributions: Money,
        savingsWithdrawals: Money,
        initialDebt: Money,
        finalDebt: Money,
        debtBorrowed: Money,
        debtRepaid: Money,
        debtInterestApplied: Money,
        internalTransfersToSavings: Money,
        internalTransfersToCash: Money,
        hasRecordedHistory: Bool
    ) {
        self.initialCash = initialCash
        self.finalCash = finalCash
        self.cashInflows = cashInflows
        self.cashOutflows = cashOutflows
        self.initialSavings = initialSavings
        self.finalSavings = finalSavings
        self.savingsContributions = savingsContributions
        self.savingsWithdrawals = savingsWithdrawals
        self.initialDebt = initialDebt
        self.finalDebt = finalDebt
        self.debtBorrowed = debtBorrowed
        self.debtRepaid = debtRepaid
        self.debtInterestApplied = debtInterestApplied
        self.internalTransfersToSavings = internalTransfersToSavings
        self.internalTransfersToCash = internalTransfersToCash
        self.hasRecordedHistory = hasRecordedHistory
    }
}

// MARK: - 12.2 Decision Summary

/// Read-only chronological entry projecting an immutable Module 4 `DecisionHistoryEntry`.
public struct ReportDecisionEntry: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let sequenceNumber: Int
    public let decisionID: String
    public let scenarioID: String
    public let world: WorldIdentifier
    public let category: DecisionCategory
    public let decisionTitle: String
    public let selectedOptionTitle: String
    public let outcomeNarrative: String
    public let educationalLesson: String
    public let cashDelta: Money
    public let savingsDelta: Money
    public let debtDelta: Money
    public let netWorthDelta: Money
    public let stabilityDelta: Int
    public let beforeNetWorth: Money
    public let afterNetWorth: Money
    public let beforeStability: Int
    public let afterStability: Int
    public let timestamp: Date
    public let isTurningPoint: Bool
    public let turningPointReason: String?
}

public struct WorldDecisionCount: Identifiable, Codable, Equatable, Sendable {
    public let world: WorldIdentifier
    public let count: Int
    public var id: String { world.rawValue }
}

public struct DecisionSummaryReport: Codable, Equatable, Sendable {
    public let totalDecisions: Int
    public let countsByWorld: [WorldDecisionCount]
    public let turningPoints: [ReportDecisionEntry]
    public let entries: [ReportDecisionEntry]
}

// MARK: - 12.3 Financial Report

public struct BalanceCompositionItem: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let label: String
    public let amount: Money
    public let isLiability: Bool

    public init(id: String, label: String, amount: Money, isLiability: Bool) {
        self.id = id
        self.label = label
        self.amount = amount
        self.isLiability = isLiability
    }
}

public struct FinancialReportOutcome: Codable, Equatable, Sendable {
    public let outcomeLabel: String
    public let outcomeExplanation: String
    public let stabilityScore: Int
    public let stabilityClassification: String
    public let compositionItems: [BalanceCompositionItem]
    public let externalInflows: Money
    public let externalOutflows: Money
    public let internalTransfers: Money
    public let netExternalCashFlow: Money
}

// MARK: - 12.4 Strengths & Weaknesses

public enum InsightKind: String, Codable, Equatable, Sendable {
    case strength = "Strength"
    case weakness = "Area to Improve"
}

public struct DecisionInsight: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let kind: InsightKind
    public let title: String
    public let evidenceDetail: String
    public let decisionQualityNote: String
    public let outcomeQualityNote: String
    public let evidenceDecisionIDs: [String]
    public let relatedLessonID: String?
}

// MARK: - 12.5 Alternative Outcome

/// Wrapper connecting a Module 8 isolated branch comparison to Module 12's report.
/// Clearly marks the alternative as hypothetical so it is never confused with actual balances.
public struct AlternativeOutcomeSummary: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let branchName: String
    public let causeDecisionTitle: String
    public let isHypothetical: Bool
    public let comparison: FutureComparison
    public let explanation: String
}

// MARK: - 12.6 Final Takeaways & Reflection

public struct ReflectionPrompt: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let question: String
    public let guidance: String
}

public struct ReflectionResponse: Identifiable, Codable, Equatable, Sendable {
    public let promptID: String
    public var answer: String
    public var updatedAt: Date

    public var id: String { promptID }
}

public struct FinalTakeaway: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let world: WorldIdentifier
    public let summary: String
    public let evidenceDetail: String
    public let actionTip: String
    public let lessonID: String?
}

// MARK: - Versioned Report Snapshot

/// Metadata envelope persisted for each generated report snapshot.
public struct ReportHistoryRecord: Identifiable, Codable, Equatable, Sendable {
    public let reportID: UUID
    public let schemaVersion: Int
    public var id: UUID { reportID }
    public let sessionID: String
    public let generatedAt: Date
    public let totalDecisions: Int
    public let finalNetWorth: Money
    public let finalStabilityScore: Int
}

/// Complete, read-only Module 12 Final Financial Report assembled from Modules 4, 8, 9, and 10.
public struct FinalFinancialReport: Identifiable, Equatable, Sendable {
    public static let currentSchemaVersion = 1

    public let reportID: UUID
    public var id: UUID { reportID }
    public let schemaVersion: Int
    public let sessionID: String
    public let generatedAt: Date
    public let isJourneyComplete: Bool
    public let balanceSummary: FinalBalanceSummary
    public let decisionSummary: DecisionSummaryReport
    public let reportOutcome: FinancialReportOutcome
    public let insights: [DecisionInsight]
    public let hasSufficientInsightData: Bool
    public let alternativeOutcomes: [AlternativeOutcomeSummary]
    public let takeaways: [FinalTakeaway]
    public let reflectionPrompts: [ReflectionPrompt]
    public let disclaimer: String
}

import Foundation

// MARK: - Versioning & Metadata

/// Separates JSON schema version, domain content version, and app compatibility version.
public struct StorageVersion: Codable, Equatable, Comparable, Sendable {
    public let schemaVersion: Int
    public let contentVersion: Int
    public let minAppVersion: String

    public init(
        schemaVersion: Int = 1,
        contentVersion: Int = 1,
        minAppVersion: String = "1.0"
    ) {
        self.schemaVersion = schemaVersion
        self.contentVersion = contentVersion
        self.minAppVersion = minAppVersion
    }

    public static func < (lhs: StorageVersion, rhs: StorageVersion) -> Bool {
        if lhs.schemaVersion != rhs.schemaVersion {
            return lhs.schemaVersion < rhs.schemaVersion
        }
        return lhs.contentVersion < rhs.contentVersion
    }

    public static let currentFinancialSchema = StorageVersion(schemaVersion: 1, contentVersion: 1, minAppVersion: "1.0")
    public static let currentSessionSchema = StorageVersion(schemaVersion: 1, contentVersion: 1, minAppVersion: "1.0")
    public static let currentScenarioSchema = StorageVersion(schemaVersion: 1, contentVersion: 1, minAppVersion: "1.0")
}

/// Safe, non-sensitive metadata attached to every persisted envelope.
public struct PersistenceMetadata: Codable, Equatable, Sendable {
    public let key: String
    public let revision: Int
    public let savedAt: Date
    public let sourceModule: String

    public init(key: String, revision: Int, savedAt: Date = Date(), sourceModule: String) {
        self.key = key
        self.revision = revision
        self.savedAt = savedAt
        self.sourceModule = sourceModule
    }
}

/// Versioned envelope wrapping any persisted Codable payload.
public struct DataEnvelope<Payload: Codable & Sendable>: Codable, Sendable {
    public let version: StorageVersion
    public let metadata: PersistenceMetadata
    public let payload: Payload

    public init(version: StorageVersion, metadata: PersistenceMetadata, payload: Payload) {
        self.version = version
        self.metadata = metadata
        self.payload = payload
    }
}

// MARK: - Financial State Record (13.2)

/// Integer-paise authoritative financial state snapshot persisted via `DataEnvelope`.
/// Net worth is always derived (`cash + savings - debt`) rather than stored separately.
public struct PersistedFinancialStateRecord: Codable, Equatable, Sendable {
    public let currencyCode: String
    public let cashMinorUnits: Int64
    public let savingsMinorUnits: Int64
    public let debtMinorUnits: Int64
    public let incomeMinorUnits: Int64
    public let expensesMinorUnits: Int64
    public let revision: Int
    public let updatedAt: Date
    public let decisionHistoryCount: Int

    public init(
        from state: FinancialState,
        revision: Int,
        decisionHistoryCount: Int
    ) {
        self.currencyCode = state.availableCash.currencyCode
        self.cashMinorUnits = state.availableCash.minorUnits
        self.savingsMinorUnits = state.savings.minorUnits
        self.debtMinorUnits = state.debt.minorUnits
        self.incomeMinorUnits = state.income.minorUnits
        self.expensesMinorUnits = state.expenses.minorUnits
        self.revision = revision
        self.updatedAt = state.updatedAt
        self.decisionHistoryCount = decisionHistoryCount
    }

    public func toFinancialState() -> FinancialState {
        FinancialState(
            availableCash: Money(minorUnits: cashMinorUnits, currencyCode: currencyCode),
            savings: Money(minorUnits: savingsMinorUnits, currencyCode: currencyCode),
            debt: Money(minorUnits: debtMinorUnits, currencyCode: currencyCode),
            income: Money(minorUnits: incomeMinorUnits, currencyCode: currencyCode),
            expenses: Money(minorUnits: expensesMinorUnits, currencyCode: currencyCode),
            updatedAt: updatedAt
        )
    }

    public var derivedNetWorthMinorUnits: Int64? {
        let (assets, assetOverflow) = cashMinorUnits.addingReportingOverflow(savingsMinorUnits)
        guard !assetOverflow else { return nil }
        let (netWorth, nwOverflow) = assets.subtractingReportingOverflow(debtMinorUnits)
        guard !nwOverflow else { return nil }
        return netWorth
    }
}

// MARK: - Session Persistence (13.3)

public enum PersistedSessionLifecycleStatus: String, Codable, Equatable, Sendable {
    case active
    case suspended
    case completed
    case reset
}

public struct PersistedSessionSnapshot: Codable, Equatable, Sendable {
    public let sessionID: UUID
    public let createdAt: Date
    public var lastPersistedAt: Date
    public var lastActivityAt: Date
    public var lastRecoveredAt: Date?
    public var currentWorld: WorldIdentifier?
    public var currentScenarioID: String?
    public var currentCheckpointID: String?
    public var activeTimelineID: String?
    public var financialRevision: Int
    public var historyRevision: Int
    public var executedDecisionIDs: [String]
    public var status: PersistedSessionLifecycleStatus

    public init(
        sessionID: UUID = UUID(),
        createdAt: Date = Date(),
        lastPersistedAt: Date = Date(),
        lastActivityAt: Date = Date(),
        lastRecoveredAt: Date? = nil,
        currentWorld: WorldIdentifier? = nil,
        currentScenarioID: String? = nil,
        currentCheckpointID: String? = nil,
        activeTimelineID: String? = nil,
        financialRevision: Int = 0,
        historyRevision: Int = 0,
        executedDecisionIDs: [String] = [],
        status: PersistedSessionLifecycleStatus = .active
    ) {
        self.sessionID = sessionID
        self.createdAt = createdAt
        self.lastPersistedAt = lastPersistedAt
        self.lastActivityAt = lastActivityAt
        self.lastRecoveredAt = lastRecoveredAt
        self.currentWorld = currentWorld
        self.currentScenarioID = currentScenarioID
        self.currentCheckpointID = currentCheckpointID
        self.activeTimelineID = activeTimelineID
        self.financialRevision = financialRevision
        self.historyRevision = historyRevision
        self.executedDecisionIDs = executedDecisionIDs
        self.status = status
    }
}

// MARK: - Recovery & Diagnostics (13.4)

public enum RecoveryLevel: String, Codable, Equatable, Sendable {
    case normal = "Normal Recovery"
    case backup = "Backup Restored"
    case checkpoint = "Checkpoint Restored"
    case safeInitialization = "Safe Initialization"
}

/// Safe diagnostic record containing no sensitive user financial balances or raw stack traces.
public struct CorruptionDiagnostic: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let dataCategory: String
    public let errorKind: String
    public let schemaVersion: Int?
    public let recoveryAction: RecoveryLevel
    public let userFriendlyMessage: String
    public let timestamp: Date

    public init(
        id: UUID = UUID(),
        dataCategory: String,
        errorKind: String,
        schemaVersion: Int?,
        recoveryAction: RecoveryLevel,
        userFriendlyMessage: String,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.dataCategory = dataCategory
        self.errorKind = errorKind
        self.schemaVersion = schemaVersion
        self.recoveryAction = recoveryAction
        self.userFriendlyMessage = userFriendlyMessage
        self.timestamp = timestamp
    }
}

public struct RecoveryResult<Value: Sendable>: Sendable {
    public let level: RecoveryLevel
    public let value: Value?
    public let diagnostics: [CorruptionDiagnostic]
    public let userMessage: String

    public var isRecovered: Bool { value != nil }

    public init(
        level: RecoveryLevel,
        value: Value?,
        diagnostics: [CorruptionDiagnostic] = [],
        userMessage: String
    ) {
        self.level = level
        self.value = value
        self.diagnostics = diagnostics
        self.userMessage = userMessage
    }
}

// MARK: - Data Ownership & Reset (13.5)

public enum DataOwnershipCategory: String, CaseIterable, Codable, Sendable {
    case bundledScenarioContent
    case appPreferences
    case onboardingState
    case simulationFinancialState
    case simulationDecisionHistory
    case simulationSession
    case worldProgress
    case timelineBranches
    case learningProgress
    case performanceAndAchievements
    case finalReportsAndReflections

    public var isSimulationData: Bool {
        switch self {
        case .bundledScenarioContent, .appPreferences, .onboardingState:
            return false
        case .simulationFinancialState, .simulationDecisionHistory, .simulationSession,
             .worldProgress, .timelineBranches, .learningProgress,
             .performanceAndAchievements, .finalReportsAndReflections:
            return true
        }
    }

    public var isDeletableOnFullReset: Bool {
        self != .bundledScenarioContent
    }
}

public enum ResetScope: String, Codable, Sendable {
    case simulationOnly
    case fullApplication
}

public struct ResetOutcome: Equatable, Sendable {
    public let scope: ResetScope
    public let succeeded: Bool
    public let clearedCategories: [DataOwnershipCategory]
    public let preservedCategories: [DataOwnershipCategory]
    public let message: String
    public let completedAt: Date
}

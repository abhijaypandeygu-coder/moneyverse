import Foundation

/// Domain-level invariants validator for persisted Module 4 financial states.
public struct FinancialStateValidator: Sendable {
    public let expectedCurrencyCode: String

    public init(expectedCurrencyCode: String = "INR") {
        self.expectedCurrencyCode = expectedCurrencyCode
    }

    public func validate(_ record: PersistedFinancialStateRecord) throws {
        guard record.currencyCode == expectedCurrencyCode else {
            throw PersistenceError.validationFailed(
                reason: "Currency mismatch: expected \(expectedCurrencyCode), found \(record.currencyCode)."
            )
        }
        guard record.cashMinorUnits >= 0 else {
            throw PersistenceError.validationFailed(reason: "Cash balance cannot be negative.")
        }
        guard record.savingsMinorUnits >= 0 else {
            throw PersistenceError.validationFailed(reason: "Savings balance cannot be negative.")
        }
        guard record.debtMinorUnits >= 0 else {
            throw PersistenceError.validationFailed(reason: "Debt balance cannot be negative.")
        }
        guard record.revision >= 0 else {
            throw PersistenceError.validationFailed(reason: "Financial state revision must be non-negative.")
        }
        guard record.decisionHistoryCount >= 0 else {
            throw PersistenceError.validationFailed(reason: "Decision history count must be non-negative.")
        }
        guard record.derivedNetWorthMinorUnits != nil else {
            throw PersistenceError.validationFailed(reason: "Integer overflow detected while computing net worth.")
        }
    }
}

/// Coordinates atomic persistence, validation, and 4-level recovery of the authoritative
/// Module 4 financial state without introducing a competing financial representation.
public actor FinancialStatePersistenceCoordinator {
    public enum Keys {
        public static let currentState = "financial.state.current"
        public static let checkpointState = "financial.state.checkpoint"
    }

    private let store: ActorFilePersistenceStore
    private let validator: FinancialStateValidator
    private let maxSupportedSchemaVersion: Int

    public init(
        store: ActorFilePersistenceStore,
        validator: FinancialStateValidator = FinancialStateValidator(),
        maxSupportedSchemaVersion: Int = StorageVersion.currentFinancialSchema.schemaVersion
    ) {
        self.store = store
        self.validator = validator
        self.maxSupportedSchemaVersion = maxSupportedSchemaVersion
    }

    public func saveState(
        _ state: FinancialState,
        revision: Int,
        decisionHistoryCount: Int,
        saveAsCheckpoint: Bool = false,
        timestamp: Date = Date()
    ) async throws {
        let record = PersistedFinancialStateRecord(
            from: state,
            revision: revision,
            decisionHistoryCount: decisionHistoryCount
        )
        try validator.validate(record)

        let envelope = DataEnvelope(
            version: StorageVersion.currentFinancialSchema,
            metadata: PersistenceMetadata(
                key: Keys.currentState,
                revision: revision,
                savedAt: timestamp,
                sourceModule: "Module4.FinancialEngine"
            ),
            payload: record
        )
        try await store.save(envelope, forKey: Keys.currentState)

        if saveAsCheckpoint {
            try await store.save(envelope, forKey: Keys.checkpointState)
        }
    }

    /// Executes 4-level recovery:
    /// 1) Primary envelope -> 2) Verified `.bak` backup -> 3) Last valid checkpoint -> 4) Safe initialization notice.
    public func recoverState() async -> RecoveryResult<PersistedFinancialStateRecord> {
        var diagnostics: [CorruptionDiagnostic] = []

        // Level 1: Primary file
        do {
            let envelope = try await store.load(DataEnvelope<PersistedFinancialStateRecord>.self, forKey: Keys.currentState)
            try validateEnvelope(envelope)
            return RecoveryResult(
                level: .normal,
                value: envelope.payload,
                diagnostics: [],
                userMessage: "Financial state restored safely."
            )
        } catch PersistenceError.notFound {
            return RecoveryResult(
                level: .safeInitialization,
                value: nil,
                diagnostics: [],
                userMessage: "No saved financial state found. Ready to start fresh."
            )
        } catch {
            diagnostics.append(
                makeDiagnostic(
                    category: "FinancialState.Primary",
                    error: error,
                    action: .backup,
                    message: "Primary financial snapshot could not be verified. Checking backup copy."
                )
            )
        }

        // Level 2: Verified backup (.bak)
        do {
            let backup = try await store.loadBackup(DataEnvelope<PersistedFinancialStateRecord>.self, forKey: Keys.currentState)
            try validateEnvelope(backup)
            return RecoveryResult(
                level: .backup,
                value: backup.payload,
                diagnostics: diagnostics,
                userMessage: "Recovered your financial state from the last verified backup."
            )
        } catch {
            diagnostics.append(
                makeDiagnostic(
                    category: "FinancialState.Backup",
                    error: error,
                    action: .checkpoint,
                    message: "Backup snapshot unavailable or invalid. Checking last consistent checkpoint."
                )
            )
        }

        // Level 3: Checkpoint snapshot
        do {
            let checkpoint = try await store.load(DataEnvelope<PersistedFinancialStateRecord>.self, forKey: Keys.checkpointState)
            try validateEnvelope(checkpoint)
            return RecoveryResult(
                level: .checkpoint,
                value: checkpoint.payload,
                diagnostics: diagnostics,
                userMessage: "Recovered your financial state from the last valid checkpoint."
            )
        } catch {
            diagnostics.append(
                makeDiagnostic(
                    category: "FinancialState.Checkpoint",
                    error: error,
                    action: .safeInitialization,
                    message: "Saved financial records could not be safely restored. Please start a fresh simulation."
                )
            )
        }

        // Level 4: Safe initialization (never silently replaces corruption with sample data)
        return RecoveryResult(
            level: .safeInitialization,
            value: nil,
            diagnostics: diagnostics,
            userMessage: "Recovery requires your action. Saved financial data could not be validated."
        )
    }

    public func clearAll() async throws {
        try await store.delete(forKey: Keys.currentState)
        try await store.delete(forKey: Keys.checkpointState)
    }

    private func validateEnvelope(_ envelope: DataEnvelope<PersistedFinancialStateRecord>) throws {
        if envelope.version.schemaVersion > maxSupportedSchemaVersion {
            throw PersistenceError.unsupportedSchema(
                found: envelope.version.schemaVersion,
                maxSupported: maxSupportedSchemaVersion
            )
        }
        try validator.validate(envelope.payload)
    }

    private func makeDiagnostic(
        category: String,
        error: Error,
        action: RecoveryLevel,
        message: String
    ) -> CorruptionDiagnostic {
        let schema: Int?
        let kind: String
        if let pErr = error as? PersistenceError {
            switch pErr {
            case .unsupportedSchema(let found, _):
                schema = found
                kind = "unsupportedSchema"
            case .decodingFailed:
                schema = nil
                kind = "decodingFailed"
            case .validationFailed:
                schema = nil
                kind = "validationFailed"
            case .notFound:
                schema = nil
                kind = "notFound"
            default:
                schema = nil
                kind = "persistenceError"
            }
        } else {
            schema = nil
            kind = "ioError"
        }

        return CorruptionDiagnostic(
            dataCategory: category,
            errorKind: kind,
            schemaVersion: schema,
            recoveryAction: action,
            userFriendlyMessage: message
        )
    }
}

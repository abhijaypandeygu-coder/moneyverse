import Foundation

/// Persists and recovers active simulation session checkpoints, timestamps,
/// and executed-decision guards to prevent duplicate execution after relaunch.
public actor SessionPersistenceService {
    public enum Keys {
        public static let activeSession = "session.active"
    }

    private let store: ActorFilePersistenceStore
    private let maxSupportedSchemaVersion: Int

    public init(
        store: ActorFilePersistenceStore,
        maxSupportedSchemaVersion: Int = StorageVersion.currentSessionSchema.schemaVersion
    ) {
        self.store = store
        self.maxSupportedSchemaVersion = maxSupportedSchemaVersion
    }

    public func saveSession(_ snapshot: PersistedSessionSnapshot, now: Date = Date()) async throws {
        var updated = snapshot
        updated.lastPersistedAt = now

        let envelope = DataEnvelope(
            version: StorageVersion.currentSessionSchema,
            metadata: PersistenceMetadata(
                key: Keys.activeSession,
                revision: updated.financialRevision,
                savedAt: now,
                sourceModule: "Module1.Session"
            ),
            payload: updated
        )
        try await store.save(envelope, forKey: Keys.activeSession)
    }

    public func recoverSession(
        expectedFinancialRevision: Int? = nil,
        now: Date = Date()
    ) async -> RecoveryResult<PersistedSessionSnapshot> {
        var diagnostics: [CorruptionDiagnostic] = []

        do {
            let envelope = try await store.load(DataEnvelope<PersistedSessionSnapshot>.self, forKey: Keys.activeSession)
            try validate(envelope: envelope, expectedFinancialRevision: expectedFinancialRevision)
            var recovered = envelope.payload
            recovered.lastRecoveredAt = now
            return RecoveryResult(
                level: .normal,
                value: recovered,
                diagnostics: [],
                userMessage: "Active session recovered."
            )
        } catch PersistenceError.notFound {
            return RecoveryResult(
                level: .safeInitialization,
                value: nil,
                diagnostics: [],
                userMessage: "No active session to recover."
            )
        } catch {
            diagnostics.append(
                CorruptionDiagnostic(
                    dataCategory: "Session.Primary",
                    errorKind: "recoveryFallback",
                    schemaVersion: nil,
                    recoveryAction: .backup,
                    userFriendlyMessage: "Session record could not be verified. Checking backup."
                )
            )
        }

        do {
            let backup = try await store.loadBackup(DataEnvelope<PersistedSessionSnapshot>.self, forKey: Keys.activeSession)
            try validate(envelope: backup, expectedFinancialRevision: expectedFinancialRevision)
            var recovered = backup.payload
            recovered.lastRecoveredAt = now
            return RecoveryResult(
                level: .backup,
                value: recovered,
                diagnostics: diagnostics,
                userMessage: "Session recovered from backup copy."
            )
        } catch {
            diagnostics.append(
                CorruptionDiagnostic(
                    dataCategory: "Session.Backup",
                    errorKind: "unavailable",
                    schemaVersion: nil,
                    recoveryAction: .safeInitialization,
                    userFriendlyMessage: "Saved session could not be restored safely."
                )
            )
            return RecoveryResult(
                level: .safeInitialization,
                value: nil,
                diagnostics: diagnostics,
                userMessage: "Session unavailable. Starting a clean session."
            )
        }
    }

    /// Returns `true` if the decision was already committed in this session.
    public func hasExecutedDecision(_ decisionID: String, in snapshot: PersistedSessionSnapshot) -> Bool {
        snapshot.executedDecisionIDs.contains(decisionID)
    }

    public func clearSession() async throws {
        try await store.delete(forKey: Keys.activeSession)
    }

    private func validate(
        envelope: DataEnvelope<PersistedSessionSnapshot>,
        expectedFinancialRevision: Int?
    ) throws {
        if envelope.version.schemaVersion > maxSupportedSchemaVersion {
            throw PersistenceError.unsupportedSchema(
                found: envelope.version.schemaVersion,
                maxSupported: maxSupportedSchemaVersion
            )
        }
        guard envelope.payload.financialRevision >= 0 else {
            throw PersistenceError.validationFailed(reason: "Invalid negative financial revision in session.")
        }
        if let expected = expectedFinancialRevision, envelope.payload.financialRevision > expected {
            throw PersistenceError.validationFailed(
                reason: "Session references a newer financial revision than the restored state."
            )
        }
    }
}

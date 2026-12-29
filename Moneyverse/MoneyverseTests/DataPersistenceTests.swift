import XCTest
@testable import moneyverse

final class DataPersistenceTests: XCTestCase {
    private func makeTempStore() -> (ActorFilePersistenceStore, URL) {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("MoneyverseM13Tests-\(UUID().uuidString)", isDirectory: true)
        return (ActorFilePersistenceStore(baseDirectory: dir), dir)
    }

    func testScenarioJSONValidatesMigratesAndRejectsUnsupportedSchema() throws {
        let service = ScenarioJSONService()

        // Valid v1
        let validData = try PersistenceTestFixtures.validScenarioJSON(schemaVersion: 1)
        let validResult = try service.decodeAndValidate(data: validData)
        XCTAssertFalse(validResult.wasMigrated)
        XCTAssertEqual(validResult.migratedSchemaVersion, 1)

        // Legacy v0 -> v1 migration
        let legacyData = try PersistenceTestFixtures.validScenarioJSON(schemaVersion: 0)
        let migratedResult = try service.decodeAndValidate(data: legacyData)
        XCTAssertTrue(migratedResult.wasMigrated)
        XCTAssertEqual(migratedResult.migratedSchemaVersion, 1)

        // Unsupported future schema v99
        let futureData = try PersistenceTestFixtures.validScenarioJSON(schemaVersion: 99)
        XCTAssertThrowsError(try service.decodeAndValidate(data: futureData)) { error in
            XCTAssertEqual(error as? PersistenceError, .unsupportedSchema(found: 99, maxSupported: 1))
        }

        // Malformed JSON
        XCTAssertThrowsError(try service.decodeAndValidate(data: PersistenceTestFixtures.malformedJSON)) { error in
            XCTAssertEqual(error as? PersistenceError, .decodingFailed(key: "scenario.json"))
        }
    }

    func testFinancialStateValidatorRejectsNegativeBalances() throws {
        let validator = FinancialStateValidator()
        XCTAssertNoThrow(try validator.validate(PersistenceTestFixtures.validFinancialRecord()))
        XCTAssertThrowsError(try validator.validate(PersistenceTestFixtures.invalidNegativeCashRecord()))
    }

    func testFinancialStateSaveRecoverAndBackupFallback() async throws {
        let (store, dir) = makeTempStore()
        defer { try? FileManager.default.removeItem(at: dir) }

        let coordinator = FinancialStatePersistenceCoordinator(store: store)
        let first = FinancialState(
            availableCash: Money(rupees: 10_000),
            savings: Money(rupees: 500),
            debt: .zeroINR,
            income: .zeroINR,
            expenses: .zeroINR
        )
        try await coordinator.saveState(first, revision: 1, decisionHistoryCount: 1, saveAsCheckpoint: true)

        let second = FinancialState(
            availableCash: Money(rupees: 8_500),
            savings: Money(rupees: 2_000),
            debt: .zeroINR,
            income: .zeroINR,
            expenses: .zeroINR
        )
        try await coordinator.saveState(second, revision: 2, decisionHistoryCount: 2, saveAsCheckpoint: false)

        // Normal recovery gets revision 2
        let normal = await coordinator.recoverState()
        XCTAssertEqual(normal.level, .normal)
        XCTAssertEqual(normal.value?.cashMinorUnits, 850_000)
        XCTAssertEqual(normal.value?.savingsMinorUnits, 200_000)

        // Corrupt primary file -> should recover revision 1 from backup (.bak)
        try await store.writeRawData(PersistenceTestFixtures.malformedJSON, forKey: FinancialStatePersistenceCoordinator.Keys.currentState)
        let backup = await coordinator.recoverState()
        XCTAssertEqual(backup.level, .backup)
        XCTAssertEqual(backup.value?.cashMinorUnits, 1_000_000)
        XCTAssertFalse(backup.diagnostics.isEmpty)
    }

    func testSessionPersistenceRecoveryAndDuplicateDecisionGuard() async throws {
        let (store, dir) = makeTempStore()
        defer { try? FileManager.default.removeItem(at: dir) }

        let service = SessionPersistenceService(store: store)
        let snapshot = PersistedSessionSnapshot(
            currentWorld: .survive,
            currentScenarioID: "survive.first_ten_thousand",
            currentCheckpointID: "cp.1",
            financialRevision: 2,
            historyRevision: 2,
            executedDecisionIDs: ["d.1", "d.2"],
            status: .active
        )
        try await service.saveSession(snapshot)

        let recovered = await service.recoverSession(expectedFinancialRevision: 2)
        XCTAssertEqual(recovered.level, .normal)
        XCTAssertNotNil(recovered.value?.lastRecoveredAt)
        let value = try XCTUnwrap(recovered.value)
        let executed = await service.hasExecutedDecision("d.1", in: value)
        let notExecuted = await service.hasExecutedDecision("d.99", in: value)
        XCTAssertTrue(executed)
        XCTAssertFalse(notExecuted)
    }

    func testResetPreservesPreferencesOnSimulationReset() async throws {
        let (store, dir) = makeTempStore()
        defer { try? FileManager.default.removeItem(at: dir) }

        let resetService = ResetManagementService(fileStore: store)
        let outcome = try await resetService.performSimulationReset {
            // Domain stores cleared hook
        }
        XCTAssertTrue(outcome.succeeded)
        XCTAssertTrue(outcome.preservedCategories.contains(.appPreferences))
        XCTAssertTrue(outcome.preservedCategories.contains(.onboardingState))
        XCTAssertTrue(outcome.clearedCategories.contains(.simulationFinancialState))
    }

    func testSampleDataIsolationAndInitialBalances() {
        let initial = SampleProfileFactory.makeInitialState()
        XCTAssertEqual(initial.availableCash, Money(rupees: 10_000))
        XCTAssertEqual(initial.savings, .zeroINR)
        XCTAssertEqual(initial.debt, .zeroINR)
        XCTAssertEqual(DemoScenarioCatalog.all.count, 12)
        XCTAssertTrue(DemoScenarioCatalog.all.allSatisfy(\.isDemoOnly))
    }
}

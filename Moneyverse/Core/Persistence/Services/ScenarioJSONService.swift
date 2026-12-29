import Foundation

/// Codable JSON package representing a versioned offline scenario definition (13.1).
public struct ScenarioJSONPackage: Codable, Equatable, Sendable {
    public let schemaVersion: Int
    public let contentVersion: Int
    public let minAppVersion: String
    public let scenarioID: String
    public let title: String
    public let world: WorldIdentifier
    public let difficulty: String
    public let characterIDs: [String]
    public let eventIDs: [String]
    public let startEventID: String
    public let nextEventDestinations: [String]
    public let learningObjectives: [String]

    public init(
        schemaVersion: Int = 1,
        contentVersion: Int = 1,
        minAppVersion: String = "1.0",
        scenarioID: String,
        title: String,
        world: WorldIdentifier,
        difficulty: String,
        characterIDs: [String],
        eventIDs: [String],
        startEventID: String,
        nextEventDestinations: [String],
        learningObjectives: [String]
    ) {
        self.schemaVersion = schemaVersion
        self.contentVersion = contentVersion
        self.minAppVersion = minAppVersion
        self.scenarioID = scenarioID
        self.title = title
        self.world = world
        self.difficulty = difficulty
        self.characterIDs = characterIDs
        self.eventIDs = eventIDs
        self.startEventID = startEventID
        self.nextEventDestinations = nextEventDestinations
        self.learningObjectives = learningObjectives
    }
}

public struct ScenarioMigrationResult: Equatable, Sendable {
    public let originalSchemaVersion: Int
    public let migratedSchemaVersion: Int
    public let wasMigrated: Bool
    public let package: ScenarioJSONPackage
}

/// Validates schema versions, migrates legacy v0 scenario envelopes safely,
/// rejects unsupported newer schemas, and loads local offline JSON resources.
public struct ScenarioJSONService: Sendable {
    public static let maxSupportedSchemaVersion = 1
    public static let validDifficulties: Set<String> = ["beginner", "intermediate", "advanced"]

    private let decoder: JSONDecoder

    public init() {
        self.decoder = JSONCodecFactory.makeDecoder()
    }

    /// Decodes, migrates (if legacy), and validates a scenario JSON payload.
    public func decodeAndValidate(data: Data) throws -> ScenarioMigrationResult {
        guard !data.isEmpty else {
            throw PersistenceError.validationFailed(reason: "Scenario JSON data is empty.")
        }

        let raw: ScenarioJSONPackage
        do {
            raw = try decoder.decode(ScenarioJSONPackage.self, from: data)
        } catch {
            throw PersistenceError.decodingFailed(key: "scenario.json")
        }

        // Reject newer unsupported schemas without attempting unsafe decoding or overwriting.
        if raw.schemaVersion > Self.maxSupportedSchemaVersion {
            throw PersistenceError.unsupportedSchema(
                found: raw.schemaVersion,
                maxSupported: Self.maxSupportedSchemaVersion
            )
        }

        // Explicit legacy migration (schema 0 -> 1).
        let wasMigrated = raw.schemaVersion == 0
        let migrated: ScenarioJSONPackage
        if wasMigrated {
            migrated = ScenarioJSONPackage(
                schemaVersion: 1,
                contentVersion: max(1, raw.contentVersion),
                minAppVersion: raw.minAppVersion.isEmpty ? "1.0" : raw.minAppVersion,
                scenarioID: raw.scenarioID,
                title: raw.title,
                world: raw.world,
                difficulty: raw.difficulty.lowercased(),
                characterIDs: raw.characterIDs,
                eventIDs: raw.eventIDs,
                startEventID: raw.startEventID,
                nextEventDestinations: raw.nextEventDestinations,
                learningObjectives: raw.learningObjectives
            )
        } else {
            migrated = raw
        }

        try validate(migrated)

        return ScenarioMigrationResult(
            originalSchemaVersion: raw.schemaVersion,
            migratedSchemaVersion: migrated.schemaVersion,
            wasMigrated: wasMigrated,
            package: migrated
        )
    }

    /// Loads a bundled JSON resource by name without requiring network access.
    public func loadBundledScenario(named name: String, in bundle: Bundle = .main) throws -> ScenarioMigrationResult {
        guard let url = bundle.url(forResource: name, withExtension: "json") else {
            throw PersistenceError.notFound(key: "\(name).json")
        }
        let data = try Data(contentsOf: url)
        return try decodeAndValidate(data: data)
    }

    public func validate(_ package: ScenarioJSONPackage) throws {
        guard !package.scenarioID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw PersistenceError.validationFailed(reason: "Scenario identifier cannot be empty.")
        }
        guard !package.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw PersistenceError.validationFailed(reason: "Scenario title cannot be empty.")
        }
        guard Self.validDifficulties.contains(package.difficulty.lowercased()) else {
            throw PersistenceError.validationFailed(reason: "Unsupported scenario difficulty: \(package.difficulty).")
        }
        guard !package.eventIDs.isEmpty else {
            throw PersistenceError.validationFailed(reason: "Scenario must contain at least one event.")
        }
        let eventSet = Set(package.eventIDs)
        guard eventSet.contains(package.startEventID) else {
            throw PersistenceError.validationFailed(reason: "Start event '\(package.startEventID)' is missing from eventIDs.")
        }
        for destination in package.nextEventDestinations where !eventSet.contains(destination) {
            throw PersistenceError.validationFailed(reason: "Branch destination '\(destination)' does not resolve to an event.")
        }
    }
}

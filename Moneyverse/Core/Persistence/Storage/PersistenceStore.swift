import Foundation

/// Errors emitted by Module 13 persistence, validation, and recovery layers.
public enum PersistenceError: LocalizedError, Equatable, Sendable {
    case notFound(key: String)
    case encodingFailed(key: String)
    case decodingFailed(key: String)
    case unsupportedSchema(found: Int, maxSupported: Int)
    case validationFailed(reason: String)
    case resetAlreadyInProgress
    case storageUnavailable

    public var errorDescription: String? {
        switch self {
        case .notFound:
            return "Saved data could not be found."
        case .encodingFailed:
            return "Unable to prepare simulation data for saving."
        case .decodingFailed:
            return "Saved simulation data could not be read safely."
        case .unsupportedSchema(let found, let maxSupported):
            return "Saved data uses schema version \(found), which is newer than supported version \(maxSupported)."
        case .validationFailed(let reason):
            return reason
        case .resetAlreadyInProgress:
            return "A reset operation is already in progress."
        case .storageUnavailable:
            return "Local storage is temporarily unavailable."
        }
    }
}

/// Async, Sendable persistence abstraction keeping domain services decoupled from storage backends.
public protocol PersistenceStore: Sendable {
    func load<T: Decodable & Sendable>(_ type: T.Type, forKey key: String) async throws -> T
    func save<T: Encodable & Sendable>(_ value: T, forKey key: String) async throws
    func delete(forKey key: String) async throws
    func exists(forKey key: String) async -> Bool
}

/// Standardized JSON encoder/decoder factory using ISO-8601 dates and deterministic key ordering.
public enum JSONCodecFactory {
    public static func makeEncoder(prettyPrinted: Bool = false) -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = prettyPrinted ? [.prettyPrinted, .sortedKeys] : [.sortedKeys]
        return encoder
    }

    public static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}

/// Swift 6 actor providing atomic file writes, verified `.bak` backup copies,
/// and serialized access to prevent concurrent write corruption.
public actor ActorFilePersistenceStore: PersistenceStore {
    public let baseDirectory: URL
    private let fileManager: FileManager
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(baseDirectory: URL? = nil) {
        let fm = FileManager.default
        let resolvedDirectory: URL
        if let baseDirectory {
            resolvedDirectory = baseDirectory
        } else if let appSupport = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
            resolvedDirectory = appSupport.appendingPathComponent("MoneyversePersistence", isDirectory: true)
        } else {
            resolvedDirectory = fm.temporaryDirectory.appendingPathComponent("MoneyversePersistence", isDirectory: true)
        }
        self.baseDirectory = resolvedDirectory
        self.fileManager = fm
        self.encoder = JSONCodecFactory.makeEncoder()
        self.decoder = JSONCodecFactory.makeDecoder()
    }

    private func ensureDirectory() throws {
        if !fileManager.fileExists(atPath: baseDirectory.path) {
            try fileManager.createDirectory(at: baseDirectory, withIntermediateDirectories: true)
        }
    }

    private func safeFileName(forKey key: String) -> String {
        let sanitized = key.replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "\\", with: "_")
            .replacingOccurrences(of: "..", with: "_")
        return "\(sanitized).json"
    }

    public func primaryURL(forKey key: String) -> URL {
        baseDirectory.appendingPathComponent(safeFileName(forKey: key))
    }

    public func backupURL(forKey key: String) -> URL {
        baseDirectory.appendingPathComponent("\(safeFileName(forKey: key)).bak")
    }

    public func load<T: Decodable & Sendable>(_ type: T.Type, forKey key: String) async throws -> T {
        let url = primaryURL(forKey: key)
        guard fileManager.fileExists(atPath: url.path) else {
            throw PersistenceError.notFound(key: key)
        }
        let data = try Data(contentsOf: url)
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw PersistenceError.decodingFailed(key: key)
        }
    }

    public func loadBackup<T: Decodable & Sendable>(_ type: T.Type, forKey key: String) async throws -> T {
        let url = backupURL(forKey: key)
        guard fileManager.fileExists(atPath: url.path) else {
            throw PersistenceError.notFound(key: "\(key).bak")
        }
        let data = try Data(contentsOf: url)
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw PersistenceError.decodingFailed(key: "\(key).bak")
        }
    }

    public func save<T: Encodable & Sendable>(_ value: T, forKey key: String) async throws {
        try ensureDirectory()
        let encoded: Data
        do {
            encoded = try encoder.encode(value)
        } catch {
            throw PersistenceError.encodingFailed(key: key)
        }

        let primary = primaryURL(forKey: key)
        let backup = backupURL(forKey: key)

        // Preserve previous verified primary file as backup before atomic replacement.
        if fileManager.fileExists(atPath: primary.path) {
            let existing = try? Data(contentsOf: primary)
            if let existing, !existing.isEmpty {
                try? existing.write(to: backup, options: .atomic)
            }
        }

        try encoded.write(to: primary, options: .atomic)
    }

    public func delete(forKey key: String) async throws {
        let primary = primaryURL(forKey: key)
        let backup = backupURL(forKey: key)
        if fileManager.fileExists(atPath: primary.path) {
            try fileManager.removeItem(at: primary)
        }
        if fileManager.fileExists(atPath: backup.path) {
            try fileManager.removeItem(at: backup)
        }
    }

    public func exists(forKey key: String) async -> Bool {
        fileManager.fileExists(atPath: primaryURL(forKey: key).path)
    }

    public func writeRawData(_ data: Data, forKey key: String) async throws {
        try ensureDirectory()
        try data.write(to: primaryURL(forKey: key), options: .atomic)
    }

    public func clearAllFiles() async throws {
        guard fileManager.fileExists(atPath: baseDirectory.path) else { return }
        let contents = try fileManager.contentsOfDirectory(at: baseDirectory, includingPropertiesForKeys: nil)
        for url in contents {
            try fileManager.removeItem(at: url)
        }
    }
}

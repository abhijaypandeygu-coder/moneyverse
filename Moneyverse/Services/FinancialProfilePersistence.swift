import Foundation

public enum FinancialProfilePersistenceError: LocalizedError, Equatable, Sendable {
    case encodingFailed
    case decodingFailed

    public var errorDescription: String? {
        switch self {
        case .encodingFailed:
            return "Unable to save your simulated financial profile."
        case .decodingFailed:
            return "Stored financial profile data could not be read."
        }
    }
}

/// Persistence abstraction decoupling financial profile storage from UI and ViewModels.
@MainActor
public protocol FinancialProfilePersisting {
    func loadProfile() throws -> FinancialProfile?
    func saveProfile(_ profile: FinancialProfile) throws
    func clearProfile()
}

/// `UserDefaults`-backed JSON persistence for `FinancialProfile`.
@MainActor
public final class UserDefaultsFinancialProfilePersistence: FinancialProfilePersisting {
    public enum Keys {
        public static let profileJSON = "moneyverse.simulation.financialProfile"
    }

    private let userDefaults: UserDefaults
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.encoder = JSONEncoder()
        self.decoder = JSONDecoder()
    }

    public func loadProfile() throws -> FinancialProfile? {
        guard let data = userDefaults.data(forKey: Keys.profileJSON) else {
            return nil
        }
        do {
            return try decoder.decode(FinancialProfile.self, from: data)
        } catch {
            throw FinancialProfilePersistenceError.decodingFailed
        }
    }

    public func saveProfile(_ profile: FinancialProfile) throws {
        do {
            let data = try encoder.encode(profile)
            userDefaults.set(data, forKey: Keys.profileJSON)
        } catch {
            throw FinancialProfilePersistenceError.encodingFailed
        }
    }

    public func clearProfile() {
        userDefaults.removeObject(forKey: Keys.profileJSON)
    }
}

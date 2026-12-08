import Foundation

/// Lightweight, offline-first persistence wrapper backed by `UserDefaults`.
///
/// Supports injecting an isolated `UserDefaults` instance for deterministic unit testing
/// and separates key-value storage from SwiftUI views.
@MainActor
public final class AppStorageManager {
    private let userDefaults: UserDefaults

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    public func bool(forKey key: String) -> Bool {
        userDefaults.bool(forKey: key)
    }

    public func set(_ value: Bool, forKey key: String) {
        userDefaults.set(value, forKey: key)
    }

    public func integer(forKey key: String) -> Int {
        userDefaults.integer(forKey: key)
    }

    public func set(_ value: Int, forKey key: String) {
        userDefaults.set(value, forKey: key)
    }

    public func string(forKey key: String) -> String? {
        userDefaults.string(forKey: key)
    }

    public func set(_ value: String?, forKey key: String) {
        userDefaults.set(value, forKey: key)
    }

    public func removeValue(forKey key: String) {
        userDefaults.removeObject(forKey: key)
    }
}

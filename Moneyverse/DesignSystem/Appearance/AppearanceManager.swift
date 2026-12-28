import Foundation
import Observation
import SwiftUI

/// Manages and persists the active `ThemeMode` (`system`, `light`, or `dark`).
@MainActor
@Observable
public final class AppearanceManager {
    public enum Keys {
        public static let selectedThemeMode = "moneyverse.appearance.themeMode"
    }

    public var themeMode: ThemeMode {
        didSet {
            storage.set(themeMode.rawValue, forKey: Keys.selectedThemeMode)
        }
    }

    private let storage: AppStorageManager

    public init(storage: AppStorageManager? = nil) {
        let resolvedStorage = storage ?? AppStorageManager()
        self.storage = resolvedStorage
        if let raw = resolvedStorage.string(forKey: Keys.selectedThemeMode),
           let savedMode = ThemeMode(rawValue: raw) {
            self.themeMode = savedMode
        } else {
            self.themeMode = .system
        }
    }

    public var preferredColorScheme: ColorScheme? {
        themeMode.colorScheme
    }

    public func setThemeMode(_ mode: ThemeMode) {
        themeMode = mode
    }
}

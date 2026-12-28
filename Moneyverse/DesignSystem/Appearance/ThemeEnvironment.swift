import SwiftUI

private struct ThemeModeEnvironmentKey: EnvironmentKey {
    static let defaultValue: ThemeMode = .system
}

public extension EnvironmentValues {
    var moneyverseThemeMode: ThemeMode {
        get { self[ThemeModeEnvironmentKey.self] }
        set { self[ThemeModeEnvironmentKey.self] = newValue }
    }
}

public struct MoneyverseThemeModifier: ViewModifier {
    @Bindable var appearanceManager: AppearanceManager

    public func body(content: Content) -> some View {
        content
            .preferredColorScheme(appearanceManager.preferredColorScheme)
            .environment(\.moneyverseThemeMode, appearanceManager.themeMode)
    }
}

public extension View {
    /// Applies the persisted MONEYVERSE appearance mode and exposes it to child views.
    func moneyverseTheme(_ appearanceManager: AppearanceManager) -> some View {
        modifier(MoneyverseThemeModifier(appearanceManager: appearanceManager))
    }
}

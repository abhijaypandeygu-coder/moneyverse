import SwiftUI

/// Enumerated semantic color tokens for programmatic lookup and preview inspection.
public enum ColorToken: String, CaseIterable, Identifiable, Sendable {
    case primary
    case secondary
    case accent
    case background
    case backgroundSecondary
    case surface
    case surfaceElevated
    case surfaceMuted
    case textPrimary
    case textSecondary
    case textTertiary
    case border
    case divider
    case positive
    case negative
    case warning
    case informational
    case disabled
    case overlay

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .primary: return "Primary"
        case .secondary: return "Secondary"
        case .accent: return "Accent"
        case .background: return "Background"
        case .backgroundSecondary: return "Background Secondary"
        case .surface: return "Surface"
        case .surfaceElevated: return "Surface Elevated"
        case .surfaceMuted: return "Surface Muted"
        case .textPrimary: return "Text Primary"
        case .textSecondary: return "Text Secondary"
        case .textTertiary: return "Text Tertiary"
        case .border: return "Border"
        case .divider: return "Divider"
        case .positive: return "Positive"
        case .negative: return "Negative"
        case .warning: return "Warning"
        case .informational: return "Informational"
        case .disabled: return "Disabled"
        case .overlay: return "Overlay"
        }
    }

    public var color: Color {
        switch self {
        case .primary: return SemanticColors.primary
        case .secondary: return SemanticColors.secondary
        case .accent: return SemanticColors.accent
        case .background: return SemanticColors.background
        case .backgroundSecondary: return SemanticColors.backgroundSecondary
        case .surface: return SemanticColors.surface
        case .surfaceElevated: return SemanticColors.surfaceElevated
        case .surfaceMuted: return SemanticColors.surfaceMuted
        case .textPrimary: return SemanticColors.textPrimary
        case .textSecondary: return SemanticColors.textSecondary
        case .textTertiary: return SemanticColors.textTertiary
        case .border: return SemanticColors.border
        case .divider: return SemanticColors.divider
        case .positive: return SemanticColors.positive
        case .negative: return SemanticColors.negative
        case .warning: return SemanticColors.warning
        case .informational: return SemanticColors.informational
        case .disabled: return SemanticColors.disabled
        case .overlay: return SemanticColors.overlay
        }
    }
}

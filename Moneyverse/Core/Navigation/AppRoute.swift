import Foundation

/// Centralized navigation routes across MONEYVERSE.
///
/// Root application flows (`welcome`, `onboarding`, `dashboard`) are coordinated by
/// `AppCoordinator`, while world routes and the Design System Lab are pushed onto `NavigationStack`.
public enum AppRoute: String, Hashable, Identifiable, Codable, Sendable, CaseIterable {
    case welcome
    case onboarding
    case dashboard
    case worldSurvive
    case worldDetect
    case worldGrow
    case worldRipple
    case designSystemPreview

    public var id: String { rawValue }

    /// Whether this route represents one of the four simulation worlds.
    public var isWorldRoute: Bool {
        switch self {
        case .worldSurvive, .worldDetect, .worldGrow, .worldRipple:
            return true
        case .welcome, .onboarding, .dashboard, .designSystemPreview:
            return false
        }
    }

    /// Whether this route is valid to push onto the dashboard `NavigationStack`.
    public var isPushable: Bool {
        isWorldRoute || self == .designSystemPreview
    }

    public var title: String {
        switch self {
        case .welcome:
            return "Welcome"
        case .onboarding:
            return "Onboarding"
        case .dashboard:
            return "Dashboard"
        case .worldSurvive:
            return "SURVIVE"
        case .worldDetect:
            return "DETECT"
        case .worldGrow:
            return "GROW"
        case .worldRipple:
            return "RIPPLE"
        case .designSystemPreview:
            return "Design System Lab"
        }
    }

    public var subtitle: String {
        switch self {
        case .welcome:
            return "Every choice has a cost."
        case .onboarding:
            return "Getting started"
        case .dashboard:
            return "Your financial universe"
        case .worldSurvive:
            return "Budgeting, financial stability, and unexpected expenses."
        case .worldDetect:
            return "Financial fraud awareness and scam detection."
        case .worldGrow:
            return "Savings, compound interest, and inflation."
        case .worldRipple:
            return "Alternative timelines and long-term consequences."
        case .designSystemPreview:
            return "Inspect colors, typography, components, motion, and themes."
        }
    }

    public var systemImage: String {
        switch self {
        case .welcome:
            return "sparkles"
        case .onboarding:
            return "rectangle.stack"
        case .dashboard:
            return "globe"
        case .worldSurvive:
            return "shield.lefthalf.filled"
        case .worldDetect:
            return "eye.trianglebadge.exclamationmark"
        case .worldGrow:
            return "chart.line.uptrend.xyaxis"
        case .worldRipple:
            return "point.3.connected.trianglepath.dotted"
        case .designSystemPreview:
            return "paintpalette"
        }
    }

    /// Maps a pushable route to its corresponding `SimulationStage`.
    public var simulationStage: SimulationStage? {
        switch self {
        case .dashboard:
            return .dashboard
        case .worldSurvive:
            return .worldSurvive
        case .worldDetect:
            return .worldDetect
        case .worldGrow:
            return .worldGrow
        case .worldRipple:
            return .worldRipple
        case .welcome, .onboarding, .designSystemPreview:
            return nil
        }
    }
}

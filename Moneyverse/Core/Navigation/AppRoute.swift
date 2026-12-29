import Foundation

/// Centralized navigation routes across MONEYVERSE.
///
/// Root application flows (`welcome`, `onboarding`, `dashboard`) are coordinated by
/// `AppCoordinator`, while world, profile, insights, goals, settings, and Design Lab
/// routes are pushed onto `NavigationStack`.
public enum AppRoute: Hashable, Identifiable, Codable, Sendable {
    case welcome
    case onboarding
    case dashboard
    case worldSurvive
    case worldDetect
    case worldGrow
    case worldRipple
    case financialProfile
    case insights
    case settings
    case goals
    case goalDetail(String)
    case learn
    case performance
    case scenarioHub
    case finalReport
    case personalBudget
    case designSystemPreview

    public var id: String {
        switch self {
        case .welcome: return "welcome"
        case .onboarding: return "onboarding"
        case .dashboard: return "dashboard"
        case .worldSurvive: return "worldSurvive"
        case .worldDetect: return "worldDetect"
        case .worldGrow: return "worldGrow"
        case .worldRipple: return "worldRipple"
        case .financialProfile: return "financialProfile"
        case .insights: return "insights"
        case .settings: return "settings"
        case .goals: return "goals"
        case .goalDetail(let goalID): return "goalDetail.\(goalID)"
        case .learn: return "learn"
        case .performance: return "performance"
        case .scenarioHub: return "scenarioHub"
        case .finalReport: return "finalReport"
        case .personalBudget: return "personalBudget"
        case .designSystemPreview: return "designSystemPreview"
        }
    }

    /// Whether this route represents one of the four simulation worlds.
    public var isWorldRoute: Bool {
        switch self {
        case .worldSurvive, .worldDetect, .worldGrow, .worldRipple:
            return true
        case .welcome, .onboarding, .dashboard, .financialProfile, .insights, .settings, .goals, .goalDetail, .learn, .performance, .scenarioHub, .finalReport, .personalBudget, .designSystemPreview:
            return false
        }
    }

    /// Whether this route is valid to push onto the dashboard `NavigationStack`.
    public var isPushable: Bool {
        switch self {
        case .welcome, .onboarding, .dashboard:
            return false
        case .worldSurvive, .worldDetect, .worldGrow, .worldRipple,
             .financialProfile, .insights, .settings, .goals, .goalDetail, .learn, .performance, .scenarioHub, .finalReport, .personalBudget, .designSystemPreview:
            return true
        }
    }

    public var title: String {
        switch self {
        case .welcome: return "Welcome"
        case .onboarding: return "Onboarding"
        case .dashboard: return "Dashboard"
        case .worldSurvive: return "SURVIVE"
        case .worldDetect: return "DETECT"
        case .worldGrow: return "GROW"
        case .worldRipple: return "RIPPLE"
        case .financialProfile: return "Financial Profile"
        case .insights: return "Financial Insights"
        case .settings: return "Settings"
        case .goals: return "Goals & Milestones"
        case .goalDetail: return "Goal Details"
        case .learn: return "LEARN"
        case .performance: return "PERFORMANCE"
        case .scenarioHub: return "STORIES"
        case .finalReport: return "FINAL REPORT"
        case .personalBudget: return "MY BUDGET"
        case .designSystemPreview: return "Design System Lab"
        }
    }

    public var subtitle: String {
        switch self {
        case .welcome: return "Every choice has a cost."
        case .onboarding: return "Getting started"
        case .dashboard: return "Your financial universe"
        case .worldSurvive: return "Learn to manage money, prioritize expenses and prepare for unexpected events."
        case .worldDetect: return "Investigate suspicious messages and recognize financial scams."
        case .worldGrow: return "Explore savings, compound interest and inflation."
        case .worldRipple: return "Discover how today's decisions shape tomorrow's financial future."
        case .financialProfile: return "Simulated identity, starting state, and journey milestones."
        case .insights: return "Observations grounded in your simulation history."
        case .settings: return "Appearance, accessibility, simulation reset, and info."
        case .goals: return "Track financial goals, objectives, and achievements."
        case .goalDetail: return "Inspect progress and learning outcomes."
        case .learn: return "Financial lessons, concept library, scam safety, and personalized reflection."
        case .performance: return "Stability, awareness, planning scores, achievements, and final evaluation."
        case .scenarioHub: return "Interactive branching stories and character-driven simulations."
        case .finalReport: return "Final balance reconciliation, decision summary, alternative outcomes, and reflection."
        case .personalBudget: return "Add your own monthly budget and track your personal expenses locally."
        case .designSystemPreview: return "Inspect colors, typography, components, motion, and themes."
        }
    }

    public var systemImage: String {
        switch self {
        case .welcome: return "sparkles"
        case .onboarding: return "rectangle.stack"
        case .dashboard: return "globe"
        case .worldSurvive: return "shield.lefthalf.filled"
        case .worldDetect: return "eye.trianglebadge.exclamationmark"
        case .worldGrow: return "chart.line.uptrend.xyaxis"
        case .worldRipple: return "point.3.connected.trianglepath.dotted"
        case .financialProfile: return "person.crop.circle"
        case .insights: return "lightbulb"
        case .settings: return "gearshape"
        case .goals: return "target"
        case .goalDetail: return "flag.checkered"
        case .learn: return "book.pages.fill"
        case .performance: return "chart.bar.doc.horizontal.fill"
        case .scenarioHub: return "text.book.closed.fill"
        case .finalReport: return "doc.richtext.fill"
        case .personalBudget: return "wallet.pass.fill"
        case .designSystemPreview: return "paintpalette"
        }
    }

    /// Maps a pushable route to its corresponding `SimulationStage`.
    public var simulationStage: SimulationStage? {
        switch self {
        case .dashboard: return .dashboard
        case .worldSurvive: return .worldSurvive
        case .worldDetect: return .worldDetect
        case .worldGrow: return .worldGrow
        case .worldRipple: return .worldRipple
        case .welcome, .onboarding, .financialProfile, .insights, .settings, .goals, .goalDetail, .learn, .performance, .scenarioHub, .finalReport, .personalBudget, .designSystemPreview:
            return nil
        }
    }
}

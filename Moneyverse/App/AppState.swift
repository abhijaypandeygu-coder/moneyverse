import Foundation

/// Top-level application state governing the root presentation flow.
public enum AppState: String, Equatable, Sendable {
    case welcome
    case onboarding
    case dashboard
}

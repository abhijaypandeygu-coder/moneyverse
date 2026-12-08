import Foundation

/// Lifecycle status of a simulation session.
public enum SessionStatus: String, Codable, Equatable, Sendable {
    case notStarted
    case active
    case completed
}

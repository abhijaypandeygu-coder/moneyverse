import Foundation

/// Compounding frequencies supported by GROW's interest and projection calculators.
public enum CompoundingFrequency: String, Codable, Equatable, CaseIterable, Identifiable, Sendable {
    case annually = "Annually"
    case semiAnnually = "Semi-Annually"
    case quarterly = "Quarterly"
    case monthly = "Monthly"
    case daily = "Daily"

    public var id: String { rawValue }

    public var periodsPerYear: Int {
        switch self {
        case .annually: return 1
        case .semiAnnually: return 2
        case .quarterly: return 4
        case .monthly: return 12
        case .daily: return 365
        }
    }
}

public enum ContributionFrequency: String, Codable, Equatable, CaseIterable, Identifiable, Sendable {
    case monthly = "Monthly"
    case quarterly = "Quarterly"
    case annually = "Annually"

    public var id: String { rawValue }

    public var periodsPerYear: Int {
        switch self {
        case .monthly: return 12
        case .quarterly: return 4
        case .annually: return 1
        }
    }
}

public enum ContributionTiming: String, Codable, Equatable, CaseIterable, Identifiable, Sendable {
    case endOfPeriod = "End of Period"
    case beginningOfPeriod = "Beginning of Period"

    public var id: String { rawValue }
}

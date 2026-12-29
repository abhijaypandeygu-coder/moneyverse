import Foundation

/// Private, on-device user identity saved strictly on the local device.
/// Never transmitted over any network or shared with another person's device.
public struct LocalUserIdentity: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var displayName: String
    public var jobRole: String
    public var ageGroup: String
    public var primaryGoal: String
    public var monthlyIncomeRange: String
    public var avatarSymbol: String
    public let createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        displayName: String,
        jobRole: String,
        ageGroup: String,
        primaryGoal: String,
        monthlyIncomeRange: String = "Prefer not to say",
        avatarSymbol: String = "person.crop.circle.fill",
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.displayName = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        self.jobRole = jobRole.trimmingCharacters(in: .whitespacesAndNewlines)
        self.ageGroup = ageGroup
        self.primaryGoal = primaryGoal
        self.monthlyIncomeRange = monthlyIncomeRange
        self.avatarSymbol = avatarSymbol
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    public static let jobOptions: [String] = [
        "Student",
        "Software Engineer",
        "Designer",
        "Freelancer",
        "Business Owner",
        "Educator",
        "Finance",
        "Other"
    ]

    public static let ageGroupOptions: [String] = [
        "Under 18",
        "18–24",
        "25–34",
        "35–49",
        "50+"
    ]

    public static let goalOptions: [String] = [
        "Build Emergency Fund",
        "Spot Financial Scams",
        "Grow My Savings",
        "Master Budgeting",
        "Plan Long-Term"
    ]

    public static let incomeRangeOptions: [String] = [
        "Prefer not to say",
        "Under ₹15,000 / mo",
        "₹15,000 – ₹40,000 / mo",
        "₹40,000 – ₹80,000 / mo",
        "₹80,000+ / mo"
    ]

    public static let avatarOptions: [String] = [
        "person.crop.circle.fill",
        "graduationcap.fill",
        "briefcase.fill",
        "sparkles",
        "leaf.fill",
        "shield.checkered"
    ]
}

/// Persists `LocalUserIdentity` exclusively to the local device's `UserDefaults`.
@MainActor
public final class LocalUserIdentityStorage {
    public enum Keys {
        public static let identityJSON = "moneyverse.localIdentity.v1"
    }

    private let userDefaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    public func load() -> LocalUserIdentity? {
        guard let data = userDefaults.data(forKey: Keys.identityJSON),
              let profile = try? decoder.decode(LocalUserIdentity.self, from: data) else {
            return nil
        }
        return profile
    }

    public func save(_ identity: LocalUserIdentity) {
        var copy = identity
        copy.updatedAt = Date()
        if let data = try? encoder.encode(copy) {
            userDefaults.set(data, forKey: Keys.identityJSON)
        }
    }

    public func clear() {
        userDefaults.removeObject(forKey: Keys.identityJSON)
    }
}

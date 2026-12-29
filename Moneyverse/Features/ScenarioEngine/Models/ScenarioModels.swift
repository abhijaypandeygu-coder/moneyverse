import Foundation

public enum ScenarioDifficulty: String, Codable, Equatable, CaseIterable, Identifiable, Sendable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"

    public var id: String { rawValue }
}

public enum ScenarioCategory: String, Codable, Equatable, CaseIterable, Identifiable, Sendable {
    case budgeting = "Budgeting"
    case emergencyManagement = "Emergency Management"
    case phishingAndScams = "Phishing & Scams"
    case savingsAndGrowth = "Savings & Growth"
    case decisionConsequences = "Decision Consequences"

    public var id: String { rawValue }
}

public enum NarrativeEventType: String, Codable, Equatable, Sendable {
    case introduction
    case dialogue
    case decision
    case evidenceReveal
    case consequence
    case learningPrompt
    case transition
    case completion
}

public enum CharacterRole: String, Codable, Equatable, Sendable {
    case participant = "Participant"
    case friend = "Friend"
    case familyMember = "Family Member"
    case mentor = "Financial Guide"
    case suspiciousSender = "Suspicious Sender"
    case narrator = "Narrator"
}

public struct CharacterProfile: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let displayName: String
    public let role: CharacterRole
    public let description: String
    public let systemImage: String
    public let communicationStyle: String

    public init(
        id: String,
        displayName: String,
        role: CharacterRole,
        description: String,
        systemImage: String = "person.circle.fill",
        communicationStyle: String
    ) {
        self.id = id
        self.displayName = displayName
        self.role = role
        self.description = description
        self.systemImage = systemImage
        self.communicationStyle = communicationStyle
    }
}

public struct BranchCondition: Codable, Equatable, Sendable {
    public enum Kind: String, Codable, Equatable, Sendable {
        case requiresFlag
        case forbidsFlag
        case minimumCashMinorUnits
        case minimumSavingsMinorUnits
    }

    public let kind: Kind
    public let flagKey: String?
    public let threshold: Int64?

    public static func requiresFlag(_ key: String) -> BranchCondition {
        BranchCondition(kind: .requiresFlag, flagKey: key, threshold: nil)
    }

    public static func minimumCash(_ amount: Money) -> BranchCondition {
        BranchCondition(kind: .minimumCashMinorUnits, flagKey: nil, threshold: amount.minorUnits)
    }

    public static func minimumSavings(_ amount: Money) -> BranchCondition {
        BranchCondition(kind: .minimumSavingsMinorUnits, flagKey: nil, threshold: amount.minorUnits)
    }
}

public struct NarrativeChoice: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let description: String
    public let destinationEventID: String
    public let setsFlag: String?
    public let conditions: [BranchCondition]
    public let financialEffects: [DecisionEffect]
    public let outcomeTemplate: String
    public let learningTakeaway: String

    public init(
        id: String,
        title: String,
        description: String,
        destinationEventID: String,
        setsFlag: String? = nil,
        conditions: [BranchCondition] = [],
        financialEffects: [DecisionEffect] = [],
        outcomeTemplate: String,
        learningTakeaway: String
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.destinationEventID = destinationEventID
        self.setsFlag = setsFlag
        self.conditions = conditions
        self.financialEffects = financialEffects
        self.outcomeTemplate = outcomeTemplate
        self.learningTakeaway = learningTakeaway
    }
}

public struct NarrativeEvent: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let type: NarrativeEventType
    public let title: String
    public let bodyTemplate: String
    public let characterID: String?
    public let choices: [NarrativeChoice]
    public let nextEventID: String?
    public let isTerminal: Bool

    public init(
        id: String,
        type: NarrativeEventType,
        title: String,
        bodyTemplate: String,
        characterID: String? = nil,
        choices: [NarrativeChoice] = [],
        nextEventID: String? = nil,
        isTerminal: Bool = false
    ) {
        self.id = id
        self.type = type
        self.title = title
        self.bodyTemplate = bodyTemplate
        self.characterID = characterID
        self.choices = choices
        self.nextEventID = nextEventID
        self.isTerminal = isTerminal
    }
}

public struct NarrativeScenarioMetadata: Codable, Equatable, Sendable {
    public let estimatedMinutes: Int
    public let learningObjectives: [String]
    public let conceptIDs: [String]
    public let prerequisiteScenarioIDs: [String]
    public let tags: [String]

    public init(
        estimatedMinutes: Int,
        learningObjectives: [String],
        conceptIDs: [String] = [],
        prerequisiteScenarioIDs: [String] = [],
        tags: [String] = []
    ) {
        self.estimatedMinutes = max(1, estimatedMinutes)
        self.learningObjectives = learningObjectives
        self.conceptIDs = conceptIDs
        self.prerequisiteScenarioIDs = prerequisiteScenarioIDs
        self.tags = tags
    }
}

public struct NarrativeScenario: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let summary: String
    public let world: WorldIdentifier
    public let category: ScenarioCategory
    public let difficulty: ScenarioDifficulty
    public let version: Int
    public let metadata: NarrativeScenarioMetadata
    public let characterIDs: [String]
    public let entryEventID: String
    public let events: [NarrativeEvent]

    public func event(withID id: String) -> NarrativeEvent? {
        events.first { $0.id == id }
    }
}

public enum ScenarioStatus: String, Codable, Equatable, Sendable {
    case locked = "Locked"
    case available = "Available"
    case inProgress = "In Progress"
    case completed = "Completed"
}

public struct NarrativeScenarioSession: Codable, Equatable, Sendable {
    public let scenarioID: String
    public var currentEventID: String
    public var visitedEventIDs: [String]
    public var flags: Set<String>
    public var chosenBranchIDs: [String]
    public var status: ScenarioStatus
    public var lastOutcomeText: String?
    public var lastTakeawayText: String?
    public var completedAt: Date?

    public init(
        scenarioID: String,
        currentEventID: String,
        visitedEventIDs: [String] = [],
        flags: Set<String> = [],
        chosenBranchIDs: [String] = [],
        status: ScenarioStatus = .inProgress,
        lastOutcomeText: String? = nil,
        lastTakeawayText: String? = nil,
        completedAt: Date? = nil
    ) {
        self.scenarioID = scenarioID
        self.currentEventID = currentEventID
        self.visitedEventIDs = visitedEventIDs
        self.flags = flags
        self.chosenBranchIDs = chosenBranchIDs
        self.status = status
        self.lastOutcomeText = lastOutcomeText
        self.lastTakeawayText = lastTakeawayText
        self.completedAt = completedAt
    }
}

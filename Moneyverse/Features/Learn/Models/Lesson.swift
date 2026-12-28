import Foundation

public enum LessonCompletionStatus: String, Codable, Equatable, Sendable {
    case notStarted = "Not Started"
    case inProgress = "In Progress"
    case completed = "Completed"
    case revisited = "Revisited"
}

public enum LessonDuration: String, Codable, Equatable, Sendable {
    case quick = "30 sec read"
    case standard = "1 min read"
    case extended = "2 min read"
}

/// Concise, scenario-linked financial lesson.
public struct Lesson: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let world: WorldIdentifier
    public let conceptCategory: ConceptCategory
    public let shortExplanation: String
    public let whyItMatters: String
    public let example: String
    public let keyTakeaway: String
    public let applicationTip: String
    public let duration: LessonDuration
    public let relatedConceptIDs: [String]
    public let relatedScenarioIDs: [String]

    public init(
        id: String,
        title: String,
        world: WorldIdentifier,
        conceptCategory: ConceptCategory,
        shortExplanation: String,
        whyItMatters: String,
        example: String,
        keyTakeaway: String,
        applicationTip: String,
        duration: LessonDuration = .standard,
        relatedConceptIDs: [String] = [],
        relatedScenarioIDs: [String] = []
    ) {
        self.id = id
        self.title = title
        self.world = world
        self.conceptCategory = conceptCategory
        self.shortExplanation = shortExplanation
        self.whyItMatters = whyItMatters
        self.example = example
        self.keyTakeaway = keyTakeaway
        self.applicationTip = applicationTip
        self.duration = duration
        self.relatedConceptIDs = relatedConceptIDs
        self.relatedScenarioIDs = relatedScenarioIDs
    }
}

public struct LessonProgressRecord: Codable, Equatable, Sendable {
    public let lessonID: String
    public var status: LessonCompletionStatus
    public var openedAt: Date?
    public var completedAt: Date?
    public var revisitCount: Int

    public init(
        lessonID: String,
        status: LessonCompletionStatus = .notStarted,
        openedAt: Date? = nil,
        completedAt: Date? = nil,
        revisitCount: Int = 0
    ) {
        self.lessonID = lessonID
        self.status = status
        self.openedAt = openedAt
        self.completedAt = completedAt
        self.revisitCount = revisitCount
    }
}

import Foundation

public enum EventStatus: String, Codable, Equatable, Sendable {
    case pending
    case active
    case resolved
    case dismissed
    case expired
}

public enum EventCategory: String, Codable, Equatable, CaseIterable, Sendable {
    case emergencyMedical = "Emergency Medical"
    case deviceRepair = "Device Repair"
    case unexpectedTravel = "Unexpected Travel"
    case delayedIncome = "Delayed Income"
    case unexpectedFee = "Unexpected Fee"
    case financialReward = "Financial Reward"
    case suspiciousPayment = "Suspicious Payment Request"
    case fraudAttempt = "Fraud Attempt"
    case financialOpportunity = "Financial Opportunity"
}

public enum EventTrigger: Codable, Equatable, Sendable {
    case immediate
    case minimumCash(Money)
    case maximumCash(Money)
    case scenarioCompleted(String)
    case worldCompleted(WorldIdentifier)
    case milestoneCompleted(String)
    case explicitScenarioInstruction(String)
}

public struct EventResolution: Codable, Equatable, Sendable {
    public let eventID: String
    public let selectedOptionID: String
    public let outcome: DecisionOutcome?
    public let resolvedAt: Date

    public init(
        eventID: String,
        selectedOptionID: String,
        outcome: DecisionOutcome?,
        resolvedAt: Date = Date()
    ) {
        self.eventID = eventID
        self.selectedOptionID = selectedOptionID
        self.outcome = outcome
        self.resolvedAt = resolvedAt
    }

    private enum CodingKeys: String, CodingKey {
        case eventID, selectedOptionID, resolvedAt
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.eventID = try container.decode(String.self, forKey: .eventID)
        self.selectedOptionID = try container.decode(String.self, forKey: .selectedOptionID)
        self.outcome = nil
        self.resolvedAt = try container.decode(Date.self, forKey: .resolvedAt)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(eventID, forKey: .eventID)
        try container.encode(selectedOptionID, forKey: .selectedOptionID)
        try container.encode(resolvedAt, forKey: .resolvedAt)
    }
}

/// Unexpected or scenario-driven financial event processed through the simulation engine.
public struct FinancialEvent: Identifiable, Codable, Equatable, Sendable {
    public let eventID: String
    public let scenarioID: String
    public let title: String
    public let description: String
    public let category: EventCategory
    public let trigger: EventTrigger
    public let resolutionOptions: [DecisionOption]
    public let world: WorldIdentifier
    public let educationalLesson: String
    public var status: EventStatus

    public var id: String { eventID }

    public init(
        eventID: String,
        scenarioID: String,
        title: String,
        description: String,
        category: EventCategory,
        trigger: EventTrigger,
        resolutionOptions: [DecisionOption],
        world: WorldIdentifier,
        educationalLesson: String,
        status: EventStatus = .pending
    ) {
        self.eventID = eventID
        self.scenarioID = scenarioID
        self.title = title
        self.description = description
        self.category = category
        self.trigger = trigger
        self.resolutionOptions = resolutionOptions
        self.world = world
        self.educationalLesson = educationalLesson
        self.status = status
    }

    public func asDecision() -> FinancialDecision {
        FinancialDecision(
            decisionID: "event.\(eventID)",
            scenarioID: scenarioID,
            world: world,
            category: mappedDecisionCategory,
            title: title,
            scenarioDescription: description,
            characterOrEvent: category.rawValue,
            options: resolutionOptions,
            allowReplay: false
        )
    }

    private var mappedDecisionCategory: DecisionCategory {
        switch category {
        case .emergencyMedical, .deviceRepair, .unexpectedTravel:
            return .emergency
        case .delayedIncome, .financialReward:
            return .income
        case .unexpectedFee:
            return .spending
        case .suspiciousPayment, .fraudAttempt:
            return .scamResponse
        case .financialOpportunity:
            return .investmentSimulation
        }
    }
}

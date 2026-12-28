import Foundation
import Observation

public enum EventEngineError: LocalizedError, Equatable, Sendable {
    case unknownEvent(String)
    case eventAlreadyResolved(String)
    case eventNotResolvable(String, status: EventStatus)

    public var errorDescription: String? {
        switch self {
        case .unknownEvent(let id):
            return "Unknown financial event: \(id)."
        case .eventAlreadyResolved(let id):
            return "Event '\(id)' has already been resolved."
        case .eventNotResolvable(let id, let status):
            return "Event '\(id)' cannot be resolved while status is \(status.rawValue)."
        }
    }
}

/// Deterministic event engine for unexpected financial situations and scenario-triggered events.
@MainActor
@Observable
public final class EventEngine {
    public private(set) var events: [String: FinancialEvent] = [:]

    private let decisionEngine: DecisionEngine

    public init(
        events: [FinancialEvent] = [],
        decisionEngine: DecisionEngine
    ) {
        self.decisionEngine = decisionEngine
        for event in events {
            register(event)
        }
    }

    public func register(_ event: FinancialEvent) {
        events[event.eventID] = event
        decisionEngine.register(event.asDecision())
    }

    public func event(withID id: String) -> FinancialEvent? {
        events[id]
    }

    /// Evaluates pending event triggers deterministically against `profile` and activates matching events.
    public func evaluateTriggers(for profile: FinancialProfile, instructionID: String? = nil) -> [FinancialEvent] {
        var newlyActivated: [FinancialEvent] = []

        for (id, var event) in events where event.status == .pending {
            if isTriggered(event.trigger, profile: profile, instructionID: instructionID) {
                event.status = .active
                events[id] = event
                newlyActivated.append(event)
            }
        }

        return newlyActivated
    }

    /// Resolves an active or pending event through `DecisionEngine` so all validation,
    /// stability, and history invariants apply uniformly.
    public func resolveEvent(
        eventID: String,
        optionID: String,
        executionID: UUID = UUID(),
        currentState: FinancialState,
        scenarioProgress: ScenarioProgress = ScenarioProgress(),
        stabilityHistory: [Int] = [],
        timestamp: Date = Date()
    ) throws -> (resultingState: FinancialState, resolution: EventResolution) {
        guard var event = events[eventID] else {
            throw EventEngineError.unknownEvent(eventID)
        }

        if event.status == .resolved {
            throw EventEngineError.eventAlreadyResolved(eventID)
        }
        guard event.status == .pending || event.status == .active else {
            throw EventEngineError.eventNotResolvable(eventID, status: event.status)
        }

        let request = DecisionExecutionRequest(
            executionID: executionID,
            decisionID: event.asDecision().decisionID,
            optionID: optionID,
            eventID: eventID,
            timestamp: timestamp
        )

        let (resultingState, outcome) = try decisionEngine.execute(
            request: request,
            currentState: currentState,
            scenarioProgress: scenarioProgress,
            stabilityHistory: stabilityHistory
        )

        event.status = .resolved
        events[eventID] = event

        let resolution = EventResolution(
            eventID: eventID,
            selectedOptionID: optionID,
            outcome: outcome,
            resolvedAt: timestamp
        )
        return (resultingState, resolution)
    }

    public func dismissEvent(eventID: String) throws {
        guard var event = events[eventID] else {
            throw EventEngineError.unknownEvent(eventID)
        }
        guard event.status != .resolved else {
            throw EventEngineError.eventAlreadyResolved(eventID)
        }
        event.status = .dismissed
        events[eventID] = event
    }

    public func resetEvents() {
        for (id, var event) in events {
            event.status = .pending
            events[id] = event
        }
    }

    private func isTriggered(
        _ trigger: EventTrigger,
        profile: FinancialProfile,
        instructionID: String?
    ) -> Bool {
        switch trigger {
        case .immediate:
            return true
        case .minimumCash(let threshold):
            return profile.financialState.availableCash >= threshold
        case .maximumCash(let threshold):
            return profile.financialState.availableCash <= threshold
        case .scenarioCompleted(let scenarioID):
            return profile.scenarioProgress.scenariosCompleted > 0 &&
                profile.scenarioProgress.activeScenarioTitle == scenarioID
        case .worldCompleted(let world):
            return profile.worldProgress.first(where: { $0.world == world })?.status == .completed
        case .milestoneCompleted(let milestoneID):
            return profile.milestones.first(where: { $0.id == milestoneID })?.isCompleted ?? false
        case .explicitScenarioInstruction(let targetID):
            return instructionID == targetID
        }
    }
}

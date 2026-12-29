import Foundation

public enum ScenarioValidationIssue: Equatable, Sendable {
    case missingEntryEvent(scenarioID: String, eventID: String)
    case duplicateEventID(scenarioID: String, eventID: String)
    case invalidDestination(scenarioID: String, sourceEventID: String, destinationID: String)
    case deadEndEvent(scenarioID: String, eventID: String)
    case missingCharacter(scenarioID: String, characterID: String)
}

/// Validates scenario graph integrity to catch broken branches, dead ends, and missing characters.
public struct ScenarioValidator: Sendable {
    public init() {}

    public func validate(
        scenario: NarrativeScenario,
        knownCharacterIDs: Set<String> = Set(ScenarioCatalog.characters.map(\.id))
    ) -> [ScenarioValidationIssue] {
        var issues: [ScenarioValidationIssue] = []

        var seenIDs = Set<String>()
        for event in scenario.events {
            if !seenIDs.insert(event.id).inserted {
                issues.append(.duplicateEventID(scenarioID: scenario.id, eventID: event.id))
            }
        }

        if !seenIDs.contains(scenario.entryEventID) {
            issues.append(.missingEntryEvent(scenarioID: scenario.id, eventID: scenario.entryEventID))
        }

        for charID in scenario.characterIDs where !knownCharacterIDs.contains(charID) {
            issues.append(.missingCharacter(scenarioID: scenario.id, characterID: charID))
        }

        for event in scenario.events {
            if let nextID = event.nextEventID, !seenIDs.contains(nextID) {
                issues.append(.invalidDestination(scenarioID: scenario.id, sourceEventID: event.id, destinationID: nextID))
            }
            for choice in event.choices where !seenIDs.contains(choice.destinationEventID) {
                issues.append(.invalidDestination(scenarioID: scenario.id, sourceEventID: event.id, destinationID: choice.destinationEventID))
            }
            if !event.isTerminal && event.nextEventID == nil && event.choices.isEmpty {
                issues.append(.deadEndEvent(scenarioID: scenario.id, eventID: event.id))
            }
        }

        return issues
    }
}

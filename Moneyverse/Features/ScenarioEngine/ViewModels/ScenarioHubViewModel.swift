import Foundation
import Observation

/// Master ViewModel orchestrating Scenario Catalog browsing, branching dialogue,
/// safe narrative template rendering, and Module 4 financial execution.
@MainActor
@Observable
public final class ScenarioHubViewModel {
    public let scenarios: [NarrativeScenario]
    public var selectedDifficulty: ScenarioDifficulty?
    public var activeScenario: NarrativeScenario?
    public var activeSession: NarrativeScenarioSession?
    public var errorMessage: String?

    public private(set) var sessions: [String: NarrativeScenarioSession]

    private let financialStateService: FinancialStateService
    private let sessionService: ScenarioSessionService
    private let branchingEngine: ScenarioBranchingEngine
    private let narrativeEngine: NarrativeEngine
    private let progressionEngine: ScenarioProgressionEngine

    private let maxTransitionsPerScenario = 32

    public init(
        scenarios: [NarrativeScenario] = ScenarioCatalog.scenarios,
        financialStateService: FinancialStateService,
        sessionService: ScenarioSessionService? = nil,
        branchingEngine: ScenarioBranchingEngine = ScenarioBranchingEngine(),
        narrativeEngine: NarrativeEngine = NarrativeEngine(),
        progressionEngine: ScenarioProgressionEngine = ScenarioProgressionEngine()
    ) {
        let resolvedSessionService = sessionService ?? ScenarioSessionService()
        self.scenarios = scenarios
        self.financialStateService = financialStateService
        self.sessionService = resolvedSessionService
        self.branchingEngine = branchingEngine
        self.narrativeEngine = narrativeEngine
        self.progressionEngine = progressionEngine
        self.sessions = resolvedSessionService.loadSessions()
    }

    public var filteredScenarios: [NarrativeScenario] {
        guard let selectedDifficulty else { return scenarios }
        return scenarios.filter { $0.difficulty == selectedDifficulty }
    }

    public func status(for scenario: NarrativeScenario) -> ScenarioStatus {
        progressionEngine.status(for: scenario, sessions: sessions)
    }

    public var currentEvent: NarrativeEvent? {
        guard let activeScenario, let activeSession else { return nil }
        return activeScenario.event(withID: activeSession.currentEventID)
    }

    public var currentCharacter: CharacterProfile? {
        ScenarioCatalog.character(withID: currentEvent?.characterID)
    }

    public func renderedBody(for event: NarrativeEvent) -> String {
        narrativeEngine.render(
            template: event.bodyTemplate,
            state: financialStateService.currentFinancialState(),
            stabilityScore: financialStateService.calculateStability().score
        )
    }

    public func isChoiceAvailable(_ choice: NarrativeChoice) -> Bool {
        branchingEngine.isChoiceAvailable(
            choice,
            flags: activeSession?.flags ?? [],
            state: financialStateService.currentFinancialState()
        )
    }

    public func startOrResumeScenario(_ scenario: NarrativeScenario) {
        errorMessage = nil
        let status = status(for: scenario)
        guard status != .locked else {
            errorMessage = "Complete prerequisite scenario(s) first to unlock \(scenario.title)."
            return
        }

        if let existing = sessions[scenario.id], existing.status == .inProgress {
            activeScenario = scenario
            activeSession = existing
        } else {
            let fresh = NarrativeScenarioSession(
                scenarioID: scenario.id,
                currentEventID: scenario.entryEventID,
                visitedEventIDs: [scenario.entryEventID],
                status: .inProgress
            )
            sessions[scenario.id] = fresh
            sessionService.saveSessions(sessions)
            activeScenario = scenario
            activeSession = fresh
        }
    }

    public func advanceLinearEvent() {
        guard let activeScenario, var session = activeSession, let event = currentEvent else { return }
        guard session.visitedEventIDs.count < maxTransitionsPerScenario else {
            errorMessage = "Maximum scenario transitions reached."
            return
        }

        if event.isTerminal {
            session.status = .completed
            session.completedAt = Date()
            persist(session)
            activeScenarioCompleteCleanup(session)
            return
        }

        guard let nextID = event.nextEventID,
              let nextEvent = activeScenario.event(withID: nextID) else {
            errorMessage = "Invalid next event reference."
            return
        }

        session.currentEventID = nextEvent.id
        session.visitedEventIDs.append(nextEvent.id)
        if nextEvent.isTerminal {
            session.status = .completed
            session.completedAt = Date()
        }
        persist(session)
    }

    public func selectChoice(_ choice: NarrativeChoice) {
        guard let activeScenario, var session = activeSession, let event = currentEvent else { return }
        errorMessage = nil

        guard isChoiceAvailable(choice) else {
            errorMessage = "Requirements for '\(choice.title)' are not currently met."
            return
        }
        guard activeScenario.event(withID: choice.destinationEventID) != nil else {
            errorMessage = "Invalid destination node."
            return
        }

        // Execute financial effects strictly through Module 4 DecisionEngine when present
        if !choice.financialEffects.isEmpty {
            let decision = FinancialDecision(
                decisionID: "story.\(activeScenario.id).\(choice.id)",
                scenarioID: activeScenario.id,
                world: activeScenario.world,
                category: .spending,
                title: event.title,
                scenarioDescription: event.bodyTemplate,
                options: [
                    DecisionOption(
                        optionID: choice.id,
                        title: choice.title,
                        description: choice.description,
                        effects: choice.financialEffects,
                        consequenceDescription: choice.outcomeTemplate,
                        educationalLesson: choice.learningTakeaway,
                        isSoundFinancialChoice: true
                    )
                ],
                allowReplay: true
            )
            financialStateService.decisionEngine.register(decision)
            do {
                try financialStateService.executeDecision(
                    DecisionExecutionRequest(decisionID: decision.decisionID, optionID: choice.id)
                )
            } catch {
                errorMessage = error.localizedDescription
                return
            }
        }

        if let flag = choice.setsFlag {
            session.flags.insert(flag)
        }
        session.chosenBranchIDs.append(choice.id)
        session.lastOutcomeText = narrativeEngine.render(
            template: choice.outcomeTemplate,
            state: financialStateService.currentFinancialState(),
            stabilityScore: financialStateService.calculateStability().score
        )
        session.lastTakeawayText = choice.learningTakeaway
        session.currentEventID = choice.destinationEventID
        session.visitedEventIDs.append(choice.destinationEventID)

        if let dest = activeScenario.event(withID: choice.destinationEventID), dest.isTerminal {
            session.status = .completed
            session.completedAt = Date()
        }
        persist(session)
    }

    public func closeActiveScenario() {
        activeScenario = nil
        activeSession = nil
        errorMessage = nil
    }

    private func persist(_ session: NarrativeScenarioSession) {
        sessions[session.scenarioID] = session
        activeSession = session
        sessionService.saveSessions(sessions)
    }

    private func activeScenarioCompleteCleanup(_ session: NarrativeScenarioSession) {
        activeSession = session
    }
}

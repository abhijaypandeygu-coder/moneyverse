import Foundation

/// Core atomic execution engine for financial decisions.
@MainActor
public final class DecisionEngine {
    private var registeredDecisions: [String: FinancialDecision] = [:]
    private let validationEngine: FinancialValidationEngine
    private let stabilityEngine: StabilityEngine
    private let historyStore: DecisionHistoryStore
    private let configuration: SimulationConfiguration

    public init(
        decisions: [FinancialDecision] = [],
        validationEngine: FinancialValidationEngine = FinancialValidationEngine(),
        stabilityEngine: StabilityEngine = StabilityEngine(),
        historyStore: DecisionHistoryStore? = nil,
        configuration: SimulationConfiguration = .default
    ) {
        self.validationEngine = validationEngine
        self.stabilityEngine = stabilityEngine
        self.historyStore = historyStore ?? DecisionHistoryStore()
        self.configuration = configuration

        for decision in decisions {
            registeredDecisions[decision.decisionID] = decision
        }
    }

    public func register(_ decision: FinancialDecision) {
        registeredDecisions[decision.decisionID] = decision
    }

    public func decision(withID id: String) -> FinancialDecision? {
        registeredDecisions[id]
    }

    /// Validates a `DecisionExecutionRequest` against `state` without mutating state or history.
    public func validate(
        request: DecisionExecutionRequest,
        against state: FinancialState
    ) throws -> (decision: FinancialDecision, option: DecisionOption, candidateState: FinancialState) {
        if historyStore.containsExecution(request.executionID) {
            throw DecisionEngineError.duplicateExecution(request.executionID)
        }

        guard let decision = registeredDecisions[request.decisionID] else {
            throw DecisionEngineError.unknownDecision(request.decisionID)
        }

        if !decision.allowReplay && historyStore.containsDecision(decision.decisionID) {
            throw DecisionEngineError.decisionAlreadyProcessed(decision.decisionID)
        }

        guard let option = decision.option(withID: request.optionID) else {
            throw DecisionEngineError.unknownOption(optionID: request.optionID, decisionID: decision.decisionID)
        }

        let candidateState: FinancialState
        do {
            candidateState = try validationEngine.applyEffects(
                option.effects,
                to: state,
                timestamp: request.timestamp
            )
        } catch let error as FinancialValidationError {
            throw DecisionEngineError.validationFailed(error)
        } catch let error as MoneyError {
            throw DecisionEngineError.moneyError(error)
        }

        return (decision, option, candidateState)
    }

    /// Atomically validates, computes stability, records chronological history,
    /// and returns the resulting `FinancialState` and `DecisionOutcome`.
    public func execute(
        request: DecisionExecutionRequest,
        currentState: FinancialState,
        scenarioProgress: ScenarioProgress = ScenarioProgress(),
        stabilityHistory: [Int] = []
    ) throws -> (resultingState: FinancialState, outcome: DecisionOutcome) {
        let (decision, option, candidateState) = try validate(request: request, against: currentState)

        let beforeStability = stabilityEngine.evaluate(
            state: currentState,
            scenarioProgress: scenarioProgress,
            history: stabilityHistory,
            configuration: configuration
        )
        let beforeSnapshot = FinancialStateSnapshot(
            state: currentState,
            stabilityScore: beforeStability.score,
            timestamp: currentState.updatedAt
        )

        var nextScenarioProgress = scenarioProgress
        nextScenarioProgress.decisionsMade += 1
        if option.isSoundFinancialChoice {
            nextScenarioProgress.correctlyIdentifiedDecisions += 1
        }

        let afterStability = stabilityEngine.evaluate(
            state: candidateState,
            scenarioProgress: nextScenarioProgress,
            history: stabilityHistory,
            configuration: configuration
        )

        do {
            try validationEngine.validateStabilityScore(afterStability.score)
        } catch let error as FinancialValidationError {
            throw DecisionEngineError.validationFailed(error)
        }

        let afterSnapshot = FinancialStateSnapshot(
            state: candidateState,
            stabilityScore: afterStability.score,
            timestamp: request.timestamp
        )

        let entry = DecisionHistoryEntry(
            executionID: request.executionID,
            decisionID: decision.decisionID,
            optionID: option.optionID,
            scenarioID: decision.scenarioID,
            world: decision.world,
            category: decision.category,
            decisionTitle: decision.title,
            selectedOptionTitle: option.title,
            beforeSnapshot: beforeSnapshot,
            afterSnapshot: afterSnapshot,
            appliedEffects: option.effects,
            outcomeNarrative: option.narrativeResponse,
            educationalLesson: option.educationalLesson,
            eventID: request.eventID,
            timestamp: request.timestamp,
            status: .succeeded
        )

        try historyStore.append(entry)

        let outcome = DecisionOutcome(
            executionID: request.executionID,
            decisionID: decision.decisionID,
            optionID: option.optionID,
            previousSnapshot: beforeSnapshot,
            resultingSnapshot: afterSnapshot,
            appliedEffects: option.effects,
            netWorthChange: afterSnapshot.netWorth - beforeSnapshot.netWorth,
            stabilityScoreChange: afterSnapshot.stabilityScore - beforeSnapshot.stabilityScore,
            narrativeResponse: option.narrativeResponse,
            educationalLesson: option.educationalLesson,
            timestamp: request.timestamp,
            status: .succeeded
        )

        return (candidateState, outcome)
    }
}

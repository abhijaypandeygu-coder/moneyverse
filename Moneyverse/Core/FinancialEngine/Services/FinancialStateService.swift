import Foundation
import Observation

/// Unified public API for MONEYVERSE's Core Financial Simulation Engine.
///
/// Coordinates `DecisionEngine`, `FinancialValidationEngine`, `StabilityEngine`,
/// `EventEngine`, `DecisionHistoryStore`, and `FinancialSimulationStore`.
@MainActor
@Observable
public final class FinancialStateService {
    public let store: FinancialSimulationStore
    public let decisionEngine: DecisionEngine
    public let validationEngine: FinancialValidationEngine
    public let stabilityEngine: StabilityEngine
    public let historyStore: DecisionHistoryStore
    public let eventEngine: EventEngine

    public init(
        store: FinancialSimulationStore,
        historyStore: DecisionHistoryStore? = nil,
        validationEngine: FinancialValidationEngine = FinancialValidationEngine(),
        stabilityEngine: StabilityEngine = StabilityEngine()
    ) {
        let resolvedHistoryStore = historyStore ?? DecisionHistoryStore()
        self.store = store
        self.historyStore = resolvedHistoryStore
        self.validationEngine = validationEngine
        self.stabilityEngine = stabilityEngine

        let decisionEngine = DecisionEngine(
            validationEngine: validationEngine,
            stabilityEngine: stabilityEngine,
            historyStore: resolvedHistoryStore,
            configuration: store.configuration
        )
        self.decisionEngine = decisionEngine
        self.eventEngine = EventEngine(decisionEngine: decisionEngine)
    }

    public func currentFinancialState() -> FinancialState {
        store.profile.financialState
    }

    public func validateDecision(_ request: DecisionExecutionRequest) throws {
        _ = try decisionEngine.validate(request: request, against: store.profile.financialState)
    }

    @discardableResult
    public func executeDecision(_ request: DecisionExecutionRequest) throws -> DecisionOutcome {
        let currentProfile = store.profile
        let (resultingState, outcome) = try decisionEngine.execute(
            request: request,
            currentState: currentProfile.financialState,
            scenarioProgress: currentProfile.scenarioProgress,
            stabilityHistory: currentProfile.stabilityHistory
        )

        let decision = decisionEngine.decision(withID: request.decisionID)
        let option = decision?.option(withID: request.optionID)

        store.applyProfileUpdate { profile in
            profile.financialState = resultingState
            profile.scenarioProgress.decisionsMade += 1
            profile.scenarioProgress.decisionsReviewed += 1
            if option?.isSoundFinancialChoice == true {
                profile.scenarioProgress.correctlyIdentifiedDecisions += 1
            }
            if let decision {
                if let worldIndex = profile.worldProgress.firstIndex(where: { $0.world == decision.world }) {
                    profile.worldProgress[worldIndex].decisionsMade += 1
                }
                profile.insights.insert(
                    FinancialInsight(
                        id: "insight.\(request.executionID.uuidString)",
                        category: decision.world.title,
                        title: decision.title,
                        explanation: outcome.educationalLesson,
                        sentiment: outcome.netWorthChange.isNegative ? .risk : .positive,
                        createdAt: request.timestamp
                    ),
                    at: 0
                )
            }
        }

        return outcome
    }

    public func calculateStability(for state: FinancialState? = nil) -> FinancialStability {
        stabilityEngine.evaluate(
            state: state ?? store.profile.financialState,
            scenarioProgress: store.profile.scenarioProgress,
            history: store.profile.stabilityHistory,
            configuration: store.configuration
        )
    }

    @discardableResult
    public func transferCashToSavings(_ amount: Money) throws -> FinancialState {
        let nextState = try validationEngine.applyEffects(
            [.transferCashToSavings(amount)],
            to: store.profile.financialState
        )
        store.applyProfileUpdate { profile in
            profile.financialState = nextState
        }
        return nextState
    }

    @discardableResult
    public func transferSavingsToCash(_ amount: Money) throws -> FinancialState {
        let nextState = try validationEngine.applyEffects(
            [.transferSavingsToCash(amount)],
            to: store.profile.financialState
        )
        store.applyProfileUpdate { profile in
            profile.financialState = nextState
        }
        return nextState
    }

    @discardableResult
    public func applyFinancialEvent(
        eventID: String,
        optionID: String,
        executionID: UUID = UUID()
    ) throws -> EventResolution {
        let (resultingState, resolution) = try eventEngine.resolveEvent(
            eventID: eventID,
            optionID: optionID,
            executionID: executionID,
            currentState: store.profile.financialState,
            scenarioProgress: store.profile.scenarioProgress,
            stabilityHistory: store.profile.stabilityHistory
        )

        store.applyProfileUpdate { profile in
            profile.financialState = resultingState
            profile.scenarioProgress.decisionsMade += 1
        }
        return resolution
    }

    public func retrieveDecisionHistory(_ query: DecisionHistoryQuery = .all) -> [DecisionHistoryEntry] {
        historyStore.query(query)
    }

    public func resetSimulation() {
        historyStore.clear()
        eventEngine.resetEvents()
        store.resetProfile()
    }
}

import Foundation

public enum TimelineBranchError: LocalizedError, Equatable, Sendable {
    case branchLimitReached(maxCount: Int)
    case circularBranchRelationship
    case invalidAlternative(String)

    public var errorDescription: String? {
        switch self {
        case .branchLimitReached(let maxCount):
            return "Maximum of \(maxCount) alternative branches reached. Remove an existing branch to create another."
        case .circularBranchRelationship:
            return "Circular branch lineage detected and rejected."
        case .invalidAlternative(let detail):
            return detail
        }
    }
}

/// Manages isolated hypothetical `TimelineBranch` creation, lineage validation,
/// branch limits, and local persistence without ever mutating original history.
@MainActor
public final class TimelineBranchService {
    public enum Keys {
        public static let branchesJSON = "moneyverse.ripple.branches"
        public static let rippleCompleted = "moneyverse.ripple.completed"
    }

    public let maxBranchCount: Int

    private let userDefaults: UserDefaults
    private let validationEngine: FinancialValidationEngine
    private let stabilityEngine: StabilityEngine
    private let consequenceEngine: ConsequenceEngine
    private let configuration: SimulationConfiguration
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(
        userDefaults: UserDefaults = .standard,
        maxBranchCount: Int = 12,
        validationEngine: FinancialValidationEngine = FinancialValidationEngine(),
        stabilityEngine: StabilityEngine = StabilityEngine(),
        consequenceEngine: ConsequenceEngine = ConsequenceEngine(),
        configuration: SimulationConfiguration = .default
    ) {
        self.userDefaults = userDefaults
        self.maxBranchCount = max(1, maxBranchCount)
        self.validationEngine = validationEngine
        self.stabilityEngine = stabilityEngine
        self.consequenceEngine = consequenceEngine
        self.configuration = configuration
    }

    public func loadBranches() -> [TimelineBranch] {
        guard let data = userDefaults.data(forKey: Keys.branchesJSON),
              let branches = try? decoder.decode([TimelineBranch].self, from: data) else {
            return []
        }
        return branches
    }

    public func saveBranches(_ branches: [TimelineBranch]) {
        if let data = try? encoder.encode(branches) {
            userDefaults.set(data, forKey: Keys.branchesJSON)
        }
    }

    public func isRippleCompleted() -> Bool {
        userDefaults.bool(forKey: Keys.rippleCompleted)
    }

    public func markRippleCompleted(in store: FinancialSimulationStore) {
        userDefaults.set(true, forKey: Keys.rippleCompleted)
        store.applyProfileUpdate { profile in
            if let index = profile.worldProgress.firstIndex(where: { $0.world == .ripple }) {
                profile.worldProgress[index].completedScenarios = profile.worldProgress[index].totalScenarios
            }
            profile.scenarioProgress.scenariosStarted = max(1, profile.scenarioProgress.scenariosStarted)
        }
    }

    /// Creates an isolated alternative branch starting from `startingSnapshot`,
    /// running all validation and stability checks through Module 4 engines.
    public func createBranch(
        name: String,
        parentTimelineID: String,
        branchingDecisionID: String,
        startingCheckpointID: String,
        startingSnapshot: FinancialStateSnapshot,
        alternativeActionTitle: String,
        alternativeEffects: [DecisionEffect],
        world: WorldIdentifier,
        existingBranches: [TimelineBranch],
        timestamp: Date = Date()
    ) throws -> TimelineBranch {
        guard existingBranches.count < maxBranchCount else {
            throw TimelineBranchError.branchLimitReached(maxCount: maxBranchCount)
        }

        let newBranchID = UUID()
        guard parentTimelineID != newBranchID.uuidString else {
            throw TimelineBranchError.circularBranchRelationship
        }

        // Reconstruct an isolated FinancialState from the immutable starting snapshot
        let isolatedState = FinancialState(
            availableCash: startingSnapshot.cashBalance,
            savings: startingSnapshot.savingsBalance,
            debt: startingSnapshot.debtBalance,
            income: .zeroINR,
            expenses: .zeroINR,
            updatedAt: startingSnapshot.timestamp
        )

        let candidateState: FinancialState
        do {
            candidateState = try validationEngine.applyEffects(
                alternativeEffects,
                to: isolatedState,
                timestamp: timestamp
            )
        } catch {
            throw TimelineBranchError.invalidAlternative(error.localizedDescription)
        }

        let stability = stabilityEngine.evaluate(
            state: candidateState,
            scenarioProgress: ScenarioProgress(),
            history: [startingSnapshot.stabilityScore],
            configuration: configuration
        )
        let resultingSnapshot = FinancialStateSnapshot(
            state: candidateState,
            stabilityScore: stability.score,
            timestamp: timestamp
        )

        let syntheticEvent = TimelineEvent(
            eventID: "branch.\(newBranchID.uuidString)",
            decisionID: branchingDecisionID,
            optionID: "alternative",
            scenarioID: "branch",
            world: world,
            category: .saving,
            title: name,
            selectedActionTitle: alternativeActionTitle,
            sequencePosition: 1,
            timestamp: timestamp,
            beforeSnapshot: startingSnapshot,
            afterSnapshot: resultingSnapshot,
            appliedEffects: alternativeEffects,
            outcomeMarker: .hypothetical,
            preCheckpointID: startingCheckpointID,
            postCheckpointID: "cp.branch.\(newBranchID.uuidString)"
        )

        let consequences = consequenceEngine.evaluateConsequences(for: syntheticEvent)

        let branch = TimelineBranch(
            branchID: newBranchID,
            name: name,
            parentTimelineID: parentTimelineID,
            branchingDecisionID: branchingDecisionID,
            startingCheckpointID: startingCheckpointID,
            alternativeActionTitle: alternativeActionTitle,
            alternativeEffects: alternativeEffects,
            createdAt: timestamp,
            startingSnapshot: startingSnapshot,
            resultingSnapshot: resultingSnapshot,
            consequences: consequences,
            status: .active
        )

        var updated = existingBranches
        updated.append(branch)
        saveBranches(updated)
        return branch
    }

    public func deleteBranch(id: UUID, from branches: [TimelineBranch]) -> [TimelineBranch] {
        let updated = branches.filter { $0.branchID != id }
        saveBranches(updated)
        return updated
    }

    public func clearAllBranches() {
        userDefaults.removeObject(forKey: Keys.branchesJSON)
        userDefaults.removeObject(forKey: Keys.rippleCompleted)
    }
}

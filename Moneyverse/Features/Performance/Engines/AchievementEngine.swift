import Foundation

/// Deterministically evaluates achievements without mutating financial state or duplicating awards.
public struct AchievementEngine: Sendable {
    public init() {}

    public struct EvaluationInput: Sendable {
        public let hasBudgetPlan: Bool
        public let hasReachedEmergencyTarget: Bool
        public let savingsAllocationsCount: Int
        public let stabilityScore: Int
        public let completedDetectCount: Int
        public let safeDetectCount: Int
        public let totalDecisionsCount: Int
        public let rippleBranchesCount: Int
        public let completedLessonsCount: Int
        public let completedWorlds: Set<WorldIdentifier>
    }

    public func evaluate(
        definitions: [AchievementDefinition] = AchievementDefinitions.all,
        input: EvaluationInput,
        previouslyUnlocked: [String: Date],
        existingEvents: [MilestoneEvent],
        now: Date = Date()
    ) -> (states: [AchievementState], updatedUnlocked: [String: Date], updatedEvents: [MilestoneEvent]) {
        var unlockedMap = previouslyUnlocked
        var events = existingEvents
        var states: [AchievementState] = []

        for def in definitions {
            let currentCount: Int
            switch def.id {
            case "ach.first_budget":
                currentCount = input.hasBudgetPlan ? 1 : 0
            case "ach.emergency_ready":
                currentCount = input.hasReachedEmergencyTarget ? 1 : 0
            case "ach.savings_starter":
                currentCount = input.savingsAllocationsCount > 0 ? 1 : 0
            case "ach.financial_resilience":
                currentCount = input.stabilityScore >= 80 ? 1 : 0
            case "ach.first_detection":
                currentCount = input.completedDetectCount
            case "ach.red_flag_recognised":
                currentCount = input.completedDetectCount
            case "ach.safe_responder":
                currentCount = input.safeDetectCount
            case "ach.consistent_planner":
                currentCount = input.totalDecisionsCount
            case "ach.future_thinker":
                currentCount = input.rippleBranchesCount
            case "ach.first_lesson":
                currentCount = input.completedLessonsCount
            case "ach.knowledge_explorer":
                currentCount = input.completedLessonsCount
            case "ach.world_survive":
                currentCount = input.completedWorlds.contains(.survive) ? 1 : 0
            case "ach.world_detect":
                currentCount = input.completedWorlds.contains(.detect) ? 1 : 0
            case "ach.world_grow":
                currentCount = input.completedWorlds.contains(.grow) ? 1 : 0
            case "ach.world_ripple":
                currentCount = input.completedWorlds.contains(.ripple) ? 1 : 0
            case "ach.journey_complete":
                currentCount = input.completedWorlds.count
            default:
                currentCount = 0
            }

            let status: AchievementStatus
            var unlockedAt = unlockedMap[def.id]

            if unlockedAt != nil || currentCount >= def.targetCount {
                status = .unlocked
                if unlockedAt == nil {
                    unlockedAt = now
                    unlockedMap[def.id] = now
                    events.insert(
                        MilestoneEvent(
                            id: "milestone.\(def.id)",
                            title: def.title,
                            description: def.description,
                            category: def.category.rawValue,
                            relatedModule: def.relatedModule,
                            timestamp: now
                        ),
                        at: 0
                    )
                }
            } else if currentCount > 0 {
                status = .inProgress
            } else {
                status = .locked
            }

            states.append(
                AchievementState(
                    definition: def,
                    status: status,
                    currentCount: min(currentCount, def.targetCount),
                    unlockedAt: unlockedAt
                )
            )
        }

        return (states, unlockedMap, events)
    }
}

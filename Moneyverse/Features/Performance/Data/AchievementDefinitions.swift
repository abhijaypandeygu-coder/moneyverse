import Foundation

/// Data-driven achievement definitions for MONEYVERSE Module 10.
public enum AchievementDefinitions {
    public static let all: [AchievementDefinition] = [
        // Financial
        AchievementDefinition(
            id: "ach.first_budget",
            title: "First Budget",
            description: "Complete your first monthly budget plan in SURVIVE.",
            category: .financial,
            systemImage: "chart.pie.fill",
            targetCount: 1,
            relatedModule: "SURVIVE"
        ),
        AchievementDefinition(
            id: "ach.emergency_ready",
            title: "Emergency Ready",
            description: "Reach your emergency savings reserve target (₹5,000).",
            category: .financial,
            systemImage: "shield.checkmark.fill",
            targetCount: 1,
            relatedModule: "SURVIVE"
        ),
        AchievementDefinition(
            id: "ach.savings_starter",
            title: "Savings Starter",
            description: "Complete your first confirmed cash-to-savings transfer.",
            category: .financial,
            systemImage: "banknote.fill",
            targetCount: 1,
            relatedModule: "GROW"
        ),
        AchievementDefinition(
            id: "ach.financial_resilience",
            title: "Financial Resilience",
            description: "Achieve a Stable (80+) Financial Stability Score.",
            category: .financial,
            systemImage: "waveform.path.ecg",
            targetCount: 1,
            relatedModule: "Core Engine"
        ),
        // Awareness
        AchievementDefinition(
            id: "ach.first_detection",
            title: "First Detection",
            description: "Complete your first simulated scam investigation.",
            category: .awareness,
            systemImage: "magnifyingglass.circle.fill",
            targetCount: 1,
            relatedModule: "DETECT"
        ),
        AchievementDefinition(
            id: "ach.red_flag_recognised",
            title: "Red Flag Recognised",
            description: "Correctly identify key warning signs across 2+ investigations.",
            category: .awareness,
            systemImage: "flag.fill",
            targetCount: 2,
            relatedModule: "DETECT"
        ),
        AchievementDefinition(
            id: "ach.safe_responder",
            title: "Safe Responder",
            description: "Choose safe responses across 3 DETECT investigations.",
            category: .awareness,
            systemImage: "lock.shield.fill",
            targetCount: 3,
            relatedModule: "DETECT"
        ),
        // Planning
        AchievementDefinition(
            id: "ach.consistent_planner",
            title: "Consistent Planner",
            description: "Record 5 financial decisions across MONEYVERSE.",
            category: .planning,
            systemImage: "calendar.badge.checkmark",
            targetCount: 5,
            relatedModule: "Core Engine"
        ),
        AchievementDefinition(
            id: "ach.future_thinker",
            title: "Future Thinker",
            description: "Explore alternative outcomes by creating a RIPPLE branch.",
            category: .planning,
            systemImage: "point.3.connected.trianglepath.dotted",
            targetCount: 1,
            relatedModule: "RIPPLE"
        ),
        // Learning
        AchievementDefinition(
            id: "ach.first_lesson",
            title: "First Lesson",
            description: "Complete your first lesson inside LEARN.",
            category: .learning,
            systemImage: "book.fill",
            targetCount: 1,
            relatedModule: "LEARN"
        ),
        AchievementDefinition(
            id: "ach.knowledge_explorer",
            title: "Knowledge Explorer",
            description: "Complete 3 financial lessons in LEARN.",
            category: .learning,
            systemImage: "books.vertical.fill",
            targetCount: 3,
            relatedModule: "LEARN"
        ),
        // World Completion
        AchievementDefinition(
            id: "ach.world_survive",
            title: "SURVIVE Completed",
            description: "Finish the first ₹10,000 monthly survival scenario.",
            category: .worldCompletion,
            systemImage: "shield.lefthalf.filled",
            targetCount: 1,
            relatedModule: "SURVIVE"
        ),
        AchievementDefinition(
            id: "ach.world_detect",
            title: "DETECT Completed",
            description: "Complete all 5 fraud-awareness investigations.",
            category: .worldCompletion,
            systemImage: "eye.trianglebadge.exclamationmark",
            targetCount: 1,
            relatedModule: "DETECT"
        ),
        AchievementDefinition(
            id: "ach.world_grow",
            title: "GROW Completed",
            description: "Complete the financial growth and inflation lab.",
            category: .worldCompletion,
            systemImage: "chart.line.uptrend.xyaxis",
            targetCount: 1,
            relatedModule: "GROW"
        ),
        AchievementDefinition(
            id: "ach.world_ripple",
            title: "RIPPLE Completed",
            description: "Complete the alternative-timeline reflection journey.",
            category: .worldCompletion,
            systemImage: "point.3.connected.trianglepath.dotted",
            targetCount: 1,
            relatedModule: "RIPPLE"
        ),
        AchievementDefinition(
            id: "ach.journey_complete",
            title: "MONEYVERSE Journey Complete",
            description: "Complete all four interconnected financial worlds.",
            category: .worldCompletion,
            systemImage: "star.circle.fill",
            targetCount: 4,
            relatedModule: "MONEYVERSE"
        )
    ]
}

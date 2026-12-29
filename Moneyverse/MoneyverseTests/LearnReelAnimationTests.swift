import SwiftUI
import XCTest
@testable import moneyverse

@MainActor
final class LearnReelAnimationTests: XCTestCase {
    private struct ExpectedLearnReel {
        let id: String
        let world: WorldIdentifier
        let expectedCategory: ReelVisualStyleCategory
    }

    /// Non-tautological derivation of all 24 LEARN Reels directly from the source data libraries
    /// (matching `LearnDashboardView.allReels` without duplicating production IDs).
    private func deriveExpectedLearnReels() -> [ExpectedLearnReel] {
        let lessons = LessonLibrary.allLessons
            .filter { $0.world != .survive }
            .map { lesson in
                ExpectedLearnReel(
                    id: lesson.id,
                    world: lesson.world,
                    expectedCategory: expectedCategory(for: lesson.world)
                )
            }

        let concepts = FinancialConceptLibrary.allConcepts
            .filter { $0.relatedWorld != .survive }
            .map { concept in
                ExpectedLearnReel(
                    id: concept.id,
                    world: concept.relatedWorld,
                    expectedCategory: expectedCategory(for: concept.relatedWorld)
                )
            }

        let scams = ScamEducationLibrary.entries.map { scam in
            ExpectedLearnReel(
                id: scam.id,
                world: .detect,
                expectedCategory: .scamAlert
            )
        }

        return lessons + concepts + scams
    }

    private func expectedCategory(for world: WorldIdentifier) -> ReelVisualStyleCategory {
        switch world {
        case .grow:
            return .dataChart
        case .detect:
            return .scamAlert
        case .ripple:
            return .branchingComparison
        case .survive:
            XCTFail("SURVIVE items must be excluded from the LEARN Reels feed.")
            return .dataChart
        }
    }

    func testAllLearnReelsHaveUniqueScene1ConceptAnimations() {
        let reels = deriveExpectedLearnReels()
        XCTAssertEqual(reels.count, 24, "Expected 7 Lessons + 14 Concepts + 3 Scam Alerts = 24 LEARN Reels.")
        XCTAssertEqual(Set(reels.map(\.id)).count, 24, "LEARN Reel IDs must be distinct.")

        let storyKinds: Set<ReelAnimationKind> = [
            .storyFirstTenThousand,
            .storyUrgentReward,
            .storyCompoundingCrossroads
        ]

        var resolvedKinds: [ReelAnimationKind] = []
        for (offset, reel) in reels.enumerated() {
            let kindAtZero = ReelAnimationKind.resolve(id: reel.id, world: reel.world, index: 0)
            let kindAtThirteen = ReelAnimationKind.resolve(id: reel.id, world: reel.world, index: 13)
            let kindAtOffset = ReelAnimationKind.resolve(id: reel.id, world: reel.world, index: offset)

            XCTAssertEqual(
                kindAtZero,
                kindAtThirteen,
                "Scene 1 animation for \(reel.id) must be index-invariant (no cyclic modulo fallback)."
            )
            XCTAssertEqual(kindAtZero, kindAtOffset)
            XCTAssertFalse(
                storyKinds.contains(kindAtZero),
                "LEARN Reel \(reel.id) must not fall back to a Story animation case."
            )

            _ = ReelVectorArtworkView(id: reel.id, world: reel.world, index: offset)
            resolvedKinds.append(kindAtZero)
        }

        XCTAssertEqual(
            Set(resolvedKinds).count,
            24,
            "All 24 LEARN Reels must map to 24 unique Scene 1 Concept animations."
        )
        XCTAssertEqual(
            ReelAnimationKind.allCases.count,
            27,
            "ReelAnimationKind must declare 24 LEARN cases + 3 Story cases."
        )
    }

    func testAllLearnReelsHaveUniqueScene2ExampleBeats() {
        let reels = deriveExpectedLearnReels()
        XCTAssertEqual(reels.count, 24)

        var resolvedBeats: [ReelExampleBeatKind] = []
        for reel in reels {
            let beat = ReelExampleBeatKind.resolve(id: reel.id)
            XCTAssertEqual(
                beat,
                LearnReelBeatRegistry.exampleBeat(for: reel.id),
                "Registry and ReelExampleBeatKind.resolve must agree for \(reel.id)."
            )
            _ = LearnReelExampleBeatView(itemID: reel.id, world: reel.world)
            resolvedBeats.append(beat)
        }

        XCTAssertEqual(
            Set(resolvedBeats).count,
            24,
            "All 24 LEARN Reels must map to 24 unique Scene 2 Example beats."
        )
        XCTAssertEqual(Set(resolvedBeats), Set(ReelExampleBeatKind.allCases))
    }

    func testAllLearnReelsHaveUniqueScene3RuleBeats() {
        let reels = deriveExpectedLearnReels()
        XCTAssertEqual(reels.count, 24)

        var resolvedRules: [ReelRuleBeatKind] = []
        for reel in reels {
            let rule = ReelRuleBeatKind.resolve(id: reel.id)
            XCTAssertEqual(
                rule,
                LearnReelBeatRegistry.ruleBeat(for: reel.id),
                "Registry and ReelRuleBeatKind.resolve must agree for \(reel.id)."
            )
            _ = LearnReelRuleBeatView(itemID: reel.id, world: reel.world)
            resolvedRules.append(rule)
        }

        XCTAssertEqual(
            Set(resolvedRules).count,
            24,
            "All 24 LEARN Reels must map to 24 unique Scene 3 Rule beats."
        )
        XCTAssertEqual(Set(resolvedRules), Set(ReelRuleBeatKind.allCases))
    }

    func testLearnReelsMatchTopicVisualCategories() {
        let reels = deriveExpectedLearnReels()
        XCTAssertEqual(reels.count, 24)

        for reel in reels {
            let registryCategory = LearnReelBeatRegistry.styleCategory(for: reel.id)
            let styleCategory = ReelVisualStyleCategory.styleCategory(for: reel.id)
            let exampleCategory = ReelExampleBeatKind.resolve(id: reel.id).styleCategory
            let ruleCategory = ReelRuleBeatKind.resolve(id: reel.id).styleCategory

            XCTAssertEqual(
                registryCategory,
                reel.expectedCategory,
                "Topic visual category mismatch in LearnReelBeatRegistry for \(reel.id)."
            )
            XCTAssertEqual(
                styleCategory,
                reel.expectedCategory,
                "Topic visual category mismatch in ReelVisualStyleCategory for \(reel.id)."
            )
            XCTAssertEqual(
                exampleCategory,
                reel.expectedCategory,
                "Scene 2 Example beat visual category mismatch for \(reel.id)."
            )
            XCTAssertEqual(
                ruleCategory,
                reel.expectedCategory,
                "Scene 3 Rule beat visual category mismatch for \(reel.id)."
            )
        }

        XCTAssertEqual(reels.filter { $0.expectedCategory == .dataChart }.count, 8)
        XCTAssertEqual(reels.filter { $0.expectedCategory == .scamAlert }.count, 12)
        XCTAssertEqual(reels.filter { $0.expectedCategory == .branchingComparison }.count, 4)
    }

    func testStoryReelsRemainCompatibleWithVectorArtwork() {
        let scenarios = ScenarioCatalog.scenarios
        XCTAssertEqual(scenarios.count, 3)

        let expectedStoryKinds: [String: ReelAnimationKind] = [
            "story.first_ten_thousand": .storyFirstTenThousand,
            "story.urgent_reward": .storyUrgentReward,
            "story.compounding_crossroads": .storyCompoundingCrossroads
        ]

        var resolvedStoryKinds: [ReelAnimationKind] = []
        for (index, scenario) in scenarios.enumerated() {
            let kindAtZero = ReelAnimationKind.resolve(id: scenario.id, world: scenario.world, index: 0)
            let kindAtThirteen = ReelAnimationKind.resolve(id: scenario.id, world: scenario.world, index: 13)
            let kindAtIndex = ReelAnimationKind.resolve(id: scenario.id, world: scenario.world, index: index)

            XCTAssertEqual(kindAtZero, kindAtThirteen, "Story animation for \(scenario.id) must be index-invariant.")
            XCTAssertEqual(kindAtZero, kindAtIndex)
            XCTAssertEqual(
                kindAtZero,
                expectedStoryKinds[scenario.id],
                "Story \(scenario.id) should resolve to its dedicated Story ReelAnimationKind."
            )

            _ = ReelVectorArtworkView(id: scenario.id, world: scenario.world, index: index)
            resolvedStoryKinds.append(kindAtZero)
        }

        XCTAssertEqual(
            Set(resolvedStoryKinds),
            Set(expectedStoryKinds.values),
            "All 3 Story scenarios must resolve cleanly to the 3 dedicated Story cases."
        )

        // Verify world-only initializer remains compatible for generic callers.
        for world in WorldIdentifier.allCases {
            _ = ReelVectorArtworkView(world: world)
        }
    }
}

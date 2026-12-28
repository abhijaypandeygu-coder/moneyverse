import Foundation
import Observation

public enum LearnTab: Int, Equatable, CaseIterable, Sendable {
    case overview = 0
    case lessons = 1
    case concepts = 2
    case scamSafety = 3
    case reflection = 4

    public var title: String {
        switch self {
        case .overview: return "Overview"
        case .lessons: return "Lessons"
        case .concepts: return "Concepts"
        case .scamSafety: return "Safety"
        case .reflection: return "Reflection"
        }
    }
}

/// Master ViewModel for Module 9 — LEARN.
@MainActor
@Observable
public final class LearnViewModel {
    public var selectedTab: LearnTab = .overview
    public var conceptSearchQuery: String = ""
    public var selectedConceptCategory: ConceptCategory?
    public var activeLesson: Lesson?
    public var activeConcept: FinancialConcept?

    public private(set) var lessonRecords: [String: LessonProgressRecord]
    public private(set) var recentConceptIDs: [String]
    public private(set) var recommendations: [LearningRecommendation]
    public private(set) var reflectionSummary: PersonalizedReflectionSummary
    public private(set) var contextualFeedbacks: [ContextualFeedback]

    public let allLessons: [Lesson] = LessonLibrary.allLessons
    public let scamEntries: [ScamEducationEntry] = ScamEducationLibrary.entries

    private let financialStateService: FinancialStateService
    private let progressService: LearningProgressService
    private let conceptService: ConceptLibraryService
    private let feedbackService: ContextualFeedbackService
    private let recommendationService: LearningRecommendationService
    private let reflectionService: PersonalizedReflectionService

    public init(
        financialStateService: FinancialStateService,
        progressService: LearningProgressService? = nil,
        conceptService: ConceptLibraryService = ConceptLibraryService(),
        feedbackService: ContextualFeedbackService = ContextualFeedbackService(),
        recommendationService: LearningRecommendationService = LearningRecommendationService(),
        reflectionService: PersonalizedReflectionService = PersonalizedReflectionService()
    ) {
        let resolvedProgress = progressService ?? LearningProgressService()
        self.financialStateService = financialStateService
        self.progressService = resolvedProgress
        self.conceptService = conceptService
        self.feedbackService = feedbackService
        self.recommendationService = recommendationService
        self.reflectionService = reflectionService

        let records = resolvedProgress.loadLessonRecords()
        let dismissed = resolvedProgress.loadDismissedRecommendationIDs()
        let entries = financialStateService.retrieveDecisionHistory()

        self.lessonRecords = records
        self.recentConceptIDs = resolvedProgress.loadRecentConceptIDs()
        self.recommendations = recommendationService.recommendLessons(
            from: entries,
            lessonRecords: records,
            dismissedIDs: dismissed
        )
        self.reflectionSummary = reflectionService.buildSummary(from: entries)
        self.contextualFeedbacks = entries.reversed().prefix(4).map { feedbackService.feedback(for: $0) }
    }

    public var completedLessonsCount: Int {
        lessonRecords.values.filter { $0.status == .completed || $0.status == .revisited }.count
    }

    public var learningProgressFraction: Double {
        guard !allLessons.isEmpty else { return 0 }
        return Double(completedLessonsCount) / Double(allLessons.count)
    }

    public var filteredConcepts: [FinancialConcept] {
        conceptService.search(query: conceptSearchQuery, category: selectedConceptCategory)
    }

    public func status(for lesson: Lesson) -> LessonCompletionStatus {
        lessonRecords[lesson.id]?.status ?? .notStarted
    }

    public func openLesson(_ lesson: Lesson) {
        let updated = progressService.markLessonOpened(lesson.id)
        lessonRecords[lesson.id] = updated
        activeLesson = lesson
    }

    public func completeLesson(_ lesson: Lesson) {
        let updated = progressService.markLessonCompleted(lesson.id)
        lessonRecords[lesson.id] = updated
        refreshRecommendations()
    }

    public func openConcept(_ concept: FinancialConcept) {
        progressService.recordConceptViewed(concept.id)
        recentConceptIDs = progressService.loadRecentConceptIDs()
        activeConcept = concept
    }

    public func relatedConcepts(for concept: FinancialConcept) -> [FinancialConcept] {
        conceptService.relatedConcepts(for: concept)
    }

    public func dismissRecommendation(_ recommendation: LearningRecommendation) {
        progressService.dismissRecommendation(recommendation.id)
        refreshRecommendations()
    }

    private func refreshRecommendations() {
        let dismissed = progressService.loadDismissedRecommendationIDs()
        let entries = financialStateService.retrieveDecisionHistory()
        recommendations = recommendationService.recommendLessons(
            from: entries,
            lessonRecords: lessonRecords,
            dismissedIDs: dismissed
        )
    }
}

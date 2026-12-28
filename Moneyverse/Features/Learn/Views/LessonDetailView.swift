import SwiftUI

/// Focused lesson reading experience answering What, Why, Example, Takeaway, and How to Apply.
public struct LessonDetailView: View {
    private let lesson: Lesson
    private let status: LessonCompletionStatus
    private let onComplete: () -> Void
    @Environment(\.dismiss) private var dismiss

    public init(
        lesson: Lesson,
        status: LessonCompletionStatus,
        onComplete: @escaping () -> Void
    ) {
        self.lesson = lesson
        self.status = status
        self.onComplete = onComplete
    }

    public var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        CategoryLabel("\(lesson.world.title) • \(lesson.duration.rawValue)", systemImage: lesson.world.systemImage)
                        Spacer()
                        StatusBadge(
                            status.rawValue,
                            tone: (status == .completed || status == .revisited) ? .positive : .informational
                        )
                    }

                    Text(lesson.title)
                        .moneyverseTypography(.worldHeadline)
                        .foregroundStyle(SemanticColors.textPrimary)

                    ElevatedCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("What It Is")
                                .moneyverseTypography(.metadataLabel)
                                .foregroundStyle(SemanticColors.accent)
                            Text(lesson.shortExplanation)
                                .moneyverseTypography(.bodyPrimary)
                                .foregroundStyle(SemanticColors.textPrimary)
                        }
                    }

                    StandardCard {
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader("Why It Matters")
                            Text(lesson.whyItMatters)
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textSecondary)

                            Divider().overlay(SemanticColors.divider)

                            SectionHeader("Everyday Example")
                            Text(lesson.example)
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textPrimary)
                        }
                    }

                    InsightCard(
                        category: "Key Takeaway",
                        title: lesson.keyTakeaway,
                        explanation: lesson.applicationTip,
                        sentiment: .positive
                    )

                    PrimaryButton(
                        (status == .completed || status == .revisited) ? "Completed — Close" : "Mark Lesson Complete",
                        systemImage: "checkmark.circle.fill"
                    ) {
                        onComplete()
                        dismiss()
                    }
                }
                .padding(24)
            }
            .moneyverseBackground(.dashboard)
            .navigationTitle("Lesson")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}

/// Detail sheet for a single canonical `FinancialConcept`.
public struct ConceptDetailView: View {
    private let concept: FinancialConcept
    private let relatedConcepts: [FinancialConcept]
    private let onSelectRelated: (FinancialConcept) -> Void
    @Environment(\.dismiss) private var dismiss

    public init(
        concept: FinancialConcept,
        relatedConcepts: [FinancialConcept],
        onSelectRelated: @escaping (FinancialConcept) -> Void
    ) {
        self.concept = concept
        self.relatedConcepts = relatedConcepts
        self.onSelectRelated = onSelectRelated
    }

    public var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    CategoryLabel(concept.category.rawValue, systemImage: concept.category.systemImage)

                    Text(concept.name)
                        .moneyverseTypography(.worldHeadline)
                        .foregroundStyle(SemanticColors.textPrimary)

                    ElevatedCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(concept.simpleDefinition)
                                .moneyverseTypography(.sectionHeading)
                                .foregroundStyle(SemanticColors.textPrimary)
                            Text(concept.detailedExplanation)
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textSecondary)
                        }
                    }

                    StandardCard {
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader("Everyday Example")
                            Text(concept.everydayExample)
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textPrimary)

                            Divider().overlay(SemanticColors.divider)

                            SectionHeader("Common Misunderstanding")
                            Text(concept.commonMisunderstanding)
                                .moneyverseTypography(.bodySecondary)
                                .foregroundStyle(SemanticColors.textSecondary)
                        }
                    }

                    InsightCard(
                        category: "Key Takeaway",
                        title: concept.keyTakeaway,
                        explanation: "Appears in \(concept.relatedWorld.title).",
                        sentiment: .positive
                    )

                    if !relatedConcepts.isEmpty {
                        SectionHeader("Related Concepts")
                        ForEach(relatedConcepts) { related in
                            SecondaryButton(related.name, systemImage: "arrow.right") {
                                onSelectRelated(related)
                            }
                        }
                    }
                }
                .padding(24)
            }
            .moneyverseBackground(.dashboard)
            .navigationTitle("Concept")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

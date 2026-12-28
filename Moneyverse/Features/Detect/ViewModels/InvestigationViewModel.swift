import Foundation
import Observation

public enum InvestigationStep: Int, Equatable, CaseIterable, Sendable {
    case inspectMessageAndEvidence = 0
    case classifyScam = 1
    case chooseDecision = 2
    case resultExplanation = 3
}

/// Coordinates a single message investigation:
/// Receive -> Inspect Evidence -> Collect Evidence -> Classify -> Decide -> Risk Explanation.
@MainActor
@Observable
public final class InvestigationViewModel {
    public let message: SuspiciousMessage
    public private(set) var session: InvestigationSession
    public private(set) var currentStep: InvestigationStep = .inspectMessageAndEvidence
    public private(set) var result: InvestigationResult?
    public var expandedEvidenceID: String?
    public var isShowingInertLinkInspector = false
    public var errorMessage: String?

    private let evidenceService: EvidenceEvaluationService
    private let identificationService: ScamIdentificationService
    private let riskService: RiskExplanationService
    private let awarenessService: AwarenessScoringService
    private let onSessionUpdated: (InvestigationSession) -> Void
    private let onCommitOutcome: (SuspiciousMessage, DetectResponseType, AwarenessScore) throws -> DecisionOutcome?

    public init(
        message: SuspiciousMessage,
        session: InvestigationSession,
        evidenceService: EvidenceEvaluationService = EvidenceEvaluationService(),
        identificationService: ScamIdentificationService = ScamIdentificationService(),
        riskService: RiskExplanationService = RiskExplanationService(),
        awarenessService: AwarenessScoringService = AwarenessScoringService(),
        onSessionUpdated: @escaping (InvestigationSession) -> Void,
        onCommitOutcome: @escaping (SuspiciousMessage, DetectResponseType, AwarenessScore) throws -> DecisionOutcome?
    ) {
        self.message = message
        self.session = session
        self.evidenceService = evidenceService
        self.identificationService = identificationService
        self.riskService = riskService
        self.awarenessService = awarenessService
        self.onSessionUpdated = onSessionUpdated
        self.onCommitOutcome = onCommitOutcome

        if session.status == .unopened {
            self.session.status = .inProgress
            onSessionUpdated(self.session)
        }
    }

    public var inspectedCount: Int {
        session.inspectedEvidenceIDs.count
    }

    public var collectedCount: Int {
        session.collectedEvidenceIDs.count
    }

    public func isInspected(_ item: EvidenceItem) -> Bool {
        session.inspectedEvidenceIDs.contains(item.id)
    }

    public func isCollected(_ item: EvidenceItem) -> Bool {
        session.collectedEvidenceIDs.contains(item.id)
    }

    public func inspectEvidence(_ item: EvidenceItem) {
        expandedEvidenceID = (expandedEvidenceID == item.id) ? nil : item.id
        if session.inspectedEvidenceIDs.insert(item.id).inserted {
            onSessionUpdated(session)
        }
    }

    public func toggleCollectEvidence(_ item: EvidenceItem) {
        session.inspectedEvidenceIDs.insert(item.id)
        if session.collectedEvidenceIDs.contains(item.id) {
            session.collectedEvidenceIDs.remove(item.id)
        } else {
            session.collectedEvidenceIDs.insert(item.id)
        }
        onSessionUpdated(session)
    }

    public func toggleCategory(_ category: ScamCategory) {
        if session.selectedCategories.contains(category) {
            session.selectedCategories.remove(category)
        } else {
            session.selectedCategories.insert(category)
        }
        onSessionUpdated(session)
    }

    public func selectResponse(_ response: DetectResponseType) {
        session.selectedResponse = response
        onSessionUpdated(session)
    }

    public func advanceToClassification() {
        currentStep = .classifyScam
    }

    public func advanceToDecision() {
        guard !session.selectedCategories.isEmpty else { return }
        currentStep = .chooseDecision
    }

    public func submitInvestigation(priorCompletedCount: Int) {
        guard let selectedResponse = session.selectedResponse else { return }
        errorMessage = nil

        let evidenceEval = evidenceService.evaluate(
            collectedIDs: session.collectedEvidenceIDs,
            inspectedIDs: session.inspectedEvidenceIDs,
            message: message
        )
        let scamEval = identificationService.evaluate(
            selected: session.selectedCategories,
            expected: message.expectedCategories
        )
        let score = awarenessService.score(
            detectionScore: scamEval.score,
            evidenceScore: evidenceEval.score,
            selectedResponse: selectedResponse,
            recommendedResponses: message.recommendedResponses,
            priorCompletedCount: priorCompletedCount
        )
        let explanation = riskService.buildExplanation(
            for: message,
            selectedResponse: selectedResponse,
            isClassificationCorrect: scamEval.isExactMatch,
            relevantFound: evidenceEval.relevantFound,
            totalRelevant: evidenceEval.totalRelevant
        )

        do {
            let outcome = try onCommitOutcome(message, selectedResponse, score)
            session.score = score
            session.status = .completed
            session.completedAt = Date()
            onSessionUpdated(session)

            result = InvestigationResult(
                messageID: message.id,
                isClassificationCorrect: scamEval.isExactMatch,
                relevantEvidenceFound: evidenceEval.relevantFound,
                totalRelevantEvidence: evidenceEval.totalRelevant,
                isSafeResponse: selectedResponse.isSafeAction,
                riskExplanation: explanation,
                awarenessScore: score,
                financialOutcome: outcome
            )
            currentStep = .resultExplanation
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

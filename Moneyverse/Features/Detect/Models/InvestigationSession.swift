import Foundation

public enum InvestigationStatus: String, Codable, Equatable, Sendable {
    case unopened = "New"
    case inProgress = "Investigating"
    case completed = "Completed"
}

/// Persistent investigation state for a single `SuspiciousMessage`.
public struct InvestigationSession: Identifiable, Codable, Equatable, Sendable {
    public let sessionID: UUID
    public let messageID: String
    public var inspectedEvidenceIDs: Set<String>
    public var collectedEvidenceIDs: Set<String>
    public var selectedCategories: Set<ScamCategory>
    public var selectedResponse: DetectResponseType?
    public var status: InvestigationStatus
    public var score: AwarenessScore?
    public var completedAt: Date?

    public var id: UUID { sessionID }

    public init(
        sessionID: UUID = UUID(),
        messageID: String,
        inspectedEvidenceIDs: Set<String> = [],
        collectedEvidenceIDs: Set<String> = [],
        selectedCategories: Set<ScamCategory> = [],
        selectedResponse: DetectResponseType? = nil,
        status: InvestigationStatus = .unopened,
        score: AwarenessScore? = nil,
        completedAt: Date? = nil
    ) {
        self.sessionID = sessionID
        self.messageID = messageID
        self.inspectedEvidenceIDs = inspectedEvidenceIDs
        self.collectedEvidenceIDs = collectedEvidenceIDs
        self.selectedCategories = selectedCategories
        self.selectedResponse = selectedResponse
        self.status = status
        self.score = score
        self.completedAt = completedAt
    }
}

public struct InvestigationResult: Equatable, Sendable {
    public let messageID: String
    public let isClassificationCorrect: Bool
    public let relevantEvidenceFound: Int
    public let totalRelevantEvidence: Int
    public let isSafeResponse: Bool
    public let riskExplanation: RiskExplanation
    public let awarenessScore: AwarenessScore
    public let financialOutcome: DecisionOutcome?
}

import Foundation

/// Fictional, inert simulated communication investigated inside DETECT.
public struct SuspiciousMessage: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let channel: MessageChannel
    public let senderName: String
    public let senderIdentifier: String
    public let subject: String?
    public let body: String
    public let receivedTimestampText: String
    public let inertURLDisplay: String?
    public let paymentRequestAmount: Money?
    public let paymentRequestReason: String?
    public let difficulty: DetectDifficulty
    public let expectedCategories: [ScamCategory]
    public let recommendedResponses: [DetectResponseType]
    public let evidence: [EvidenceItem]
    public let financialDecision: FinancialDecision
    public let warningSigns: [String]
    public let potentialConsequences: [String]
    public let safeNextSteps: [String]
    public let educationalSummary: String

    public init(
        id: String,
        channel: MessageChannel,
        senderName: String,
        senderIdentifier: String,
        subject: String? = nil,
        body: String,
        receivedTimestampText: String,
        inertURLDisplay: String? = nil,
        paymentRequestAmount: Money? = nil,
        paymentRequestReason: String? = nil,
        difficulty: DetectDifficulty,
        expectedCategories: [ScamCategory],
        recommendedResponses: [DetectResponseType],
        evidence: [EvidenceItem],
        financialDecision: FinancialDecision,
        warningSigns: [String],
        potentialConsequences: [String],
        safeNextSteps: [String],
        educationalSummary: String
    ) {
        self.id = id
        self.channel = channel
        self.senderName = senderName
        self.senderIdentifier = senderIdentifier
        self.subject = subject
        self.body = body
        self.receivedTimestampText = receivedTimestampText
        self.inertURLDisplay = inertURLDisplay
        self.paymentRequestAmount = paymentRequestAmount
        self.paymentRequestReason = paymentRequestReason
        self.difficulty = difficulty
        self.expectedCategories = expectedCategories
        self.recommendedResponses = recommendedResponses
        self.evidence = evidence
        self.financialDecision = financialDecision
        self.warningSigns = warningSigns
        self.potentialConsequences = potentialConsequences
        self.safeNextSteps = safeNextSteps
        self.educationalSummary = educationalSummary
    }
}

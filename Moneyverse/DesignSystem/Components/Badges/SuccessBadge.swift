import SwiftUI

/// Semantic positive outcome badge using green tint and an explicit checkmark symbol.
public struct SuccessBadge: View {
    private let title: String
    private let systemImage: String

    public init(_ title: String, systemImage: String = "checkmark.circle.fill") {
        self.title = title
        self.systemImage = systemImage
    }

    public var body: some View {
        StatusBadge(title, systemImage: systemImage, tone: .positive)
    }
}

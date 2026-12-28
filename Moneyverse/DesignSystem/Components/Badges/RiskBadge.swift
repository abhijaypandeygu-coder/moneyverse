import SwiftUI

/// Semantic risk/warning badge using coral tint and an explicit warning symbol.
public struct RiskBadge: View {
    private let title: String
    private let systemImage: String

    public init(_ title: String, systemImage: String = "exclamationmark.triangle.fill") {
        self.title = title
        self.systemImage = systemImage
    }

    public var body: some View {
        StatusBadge(title, systemImage: systemImage, tone: .negative)
    }
}

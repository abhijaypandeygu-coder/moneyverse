import SwiftUI

/// Informational badge for neutral callouts and educational hints.
public struct InformationBadge: View {
    private let title: String
    private let systemImage: String

    public init(_ title: String, systemImage: String = "info.circle.fill") {
        self.title = title
        self.systemImage = systemImage
    }

    public var body: some View {
        StatusBadge(title, systemImage: systemImage, tone: .informational)
    }
}

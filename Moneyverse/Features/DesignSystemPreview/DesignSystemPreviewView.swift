import SwiftUI

/// Dedicated Design System Preview Lab for inspecting colors, typography,
/// reusable components, animations, appearances, and accessibility.
public struct DesignSystemPreviewView: View {
    public enum Section: String, CaseIterable, Identifiable {
        case colors = "Colors"
        case typography = "Typography"
        case components = "Components"
        case motion = "Motion"
        case appearance = "Theme"

        public var id: String { rawValue }
    }

    @Bindable var appearanceManager: AppearanceManager
    @State private var selectedSection: Section = .colors

    public init(appearanceManager: AppearanceManager) {
        self.appearanceManager = appearanceManager
    }

    public var body: some View {
        VStack(spacing: 0) {
            Picker("Section", selection: $selectedSection) {
                ForEach(Section.allCases) { section in
                    Text(section.rawValue).tag(section)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)

            ScrollView(.vertical, showsIndicators: false) {
                Group {
                    switch selectedSection {
                    case .colors:
                        ColorPreviewView()
                    case .typography:
                        TypographyLabView()
                    case .components:
                        ComponentPreviewView()
                    case .motion:
                        AnimationPreviewView()
                    case .appearance:
                        ThemePreviewView(appearanceManager: appearanceManager)
                    }
                }
                .padding(24)
                .frame(maxWidth: 880)
                .frame(maxWidth: .infinity)
            }
        }
        .moneyverseBackground(.dashboard)
        .navigationTitle("Design System Lab")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}

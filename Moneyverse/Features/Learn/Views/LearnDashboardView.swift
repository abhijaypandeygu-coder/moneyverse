import SwiftUI

/// Sub-topic filter pills inside the 100% Reels-driven LEARN experience.
private enum LearnReelTopic: String, CaseIterable, Identifiable {
    case all = "All"
    case lessons = "Lessons"
    case concepts = "Concepts"
    case scams = "Scam Alerts"
    case growth = "Growth"
    case choices = "Choices"

    var id: String { rawValue }
}

/// Unified model turning Lessons, Financial Concepts, and Scam Guides into swipeable Reels.
private struct LearnReelItem: Identifiable {
    let id: String
    let topic: LearnReelTopic
    let world: WorldIdentifier
    let eyebrow: String
    let badge: String
    let title: String
    let primaryText: String
    let visualStepTitle: String
    let visualStepBody: String
    let takeaway: String
    let sourceLesson: Lesson?
}

/// 100% Reels-only LEARN experience — no Library tab.
/// Covers every lesson, core financial concept, and scam safety guide with layered
/// vector animations, animated visual beats, sound cues, and offline voice narration.
public struct LearnDashboardView: View {
    @State private var viewModel: LearnViewModel
    @State private var selectedTopic: LearnReelTopic = .all
    @State private var likedIDs: Set<String> = []
    @State private var completedConceptIDs: Set<String> = []
    @State private var narrator = ReelSpeechNarrator()
    @State private var isAudioEnabledByDefault = true
    @State private var visibleReelID: String?

    private let soundManager: SoundManager
    private let languageManager: LanguageManager
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(coordinator: AppCoordinator) {
        let vm = LearnViewModel(financialStateService: coordinator.financialStateService)
        self._viewModel = State(initialValue: vm)
        self.soundManager = coordinator.dependencies.soundManager
        self.languageManager = coordinator.dependencies.languageManager
    }

    private var allReels: [LearnReelItem] {
        let lang = languageManager.selectedLanguage
        var items: [LearnReelItem] = []

        // 1. Lessons (translated offline when available)
        for lesson in LessonLibrary.allLessons where lesson.world != .survive {
            let localized = ReelContentLocalizer.localize(lesson: lesson, for: lang)
            items.append(
                LearnReelItem(
                    id: lesson.id,
                    topic: lesson.world == .grow ? .growth : (lesson.world == .ripple ? .choices : .lessons),
                    world: lesson.world,
                    eyebrow: "\(lesson.world.title) · LESSON",
                    badge: lesson.duration.rawValue,
                    title: localized.title,
                    primaryText: localized.explanation,
                    visualStepTitle: ReelContentLocalizer.realExampleLabel(for: lang),
                    visualStepBody: localized.example,
                    takeaway: localized.takeaway,
                    sourceLesson: lesson
                )
            )
        }

        // 2. Every Financial Concept from Module 9
        for concept in FinancialConceptLibrary.allConcepts where concept.relatedWorld != .survive {
            items.append(
                LearnReelItem(
                    id: concept.id,
                    topic: concept.relatedWorld == .grow ? .growth : (concept.relatedWorld == .ripple ? .choices : .concepts),
                    world: concept.relatedWorld,
                    eyebrow: "CONCEPT · \(concept.category.rawValue.uppercased())",
                    badge: "Quick Concept",
                    title: concept.name,
                    primaryText: concept.simpleDefinition,
                    visualStepTitle: "EVERYDAY EXAMPLE",
                    visualStepBody: concept.everydayExample,
                    takeaway: concept.keyTakeaway,
                    sourceLesson: nil
                )
            )
        }

        // 3. Every Scam Safety Alert
        for scam in ScamEducationLibrary.entries {
            items.append(
                LearnReelItem(
                    id: scam.id,
                    topic: .scams,
                    world: .detect,
                    eyebrow: "SCAM ALERT · \(scam.scamType.uppercased())",
                    badge: "Safety Rule",
                    title: scam.title,
                    primaryText: scam.warningSigns.joined(separator: " • "),
                    visualStepTitle: "SAFE RESPONSE",
                    visualStepBody: scam.safeResponse,
                    takeaway: scam.manipulationTactic,
                    sourceLesson: nil
                )
            )
        }

        return items
    }

    private var filteredReels: [LearnReelItem] {
        guard selectedTopic != .all else { return allReels }
        return allReels.filter { $0.topic == selectedTopic }
    }

    public var body: some View {
        ZStack(alignment: .top) {
            GeometryReader { geo in
                let reels = filteredReels
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 0) {
                        ForEach(Array(reels.enumerated()), id: \.element.id) { index, item in
                            MultiLayerLearnReelCard(
                                item: item,
                                index: index,
                                total: reels.count,
                                isLiked: likedIDs.contains(item.id),
                                isCompleted: isItemCompleted(item),
                                isNarrating: narrator.activeCardID == item.id && narrator.isSpeaking,
                                languageManager: languageManager,
                                onToggleLike: {
                                    soundManager.play(.tap)
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.55)) {
                                        if likedIDs.contains(item.id) { likedIDs.remove(item.id) } else { likedIDs.insert(item.id) }
                                    }
                                },
                                onToggleComplete: {
                                    soundManager.play(.success)
                                    if let lesson = item.sourceLesson {
                                        viewModel.completeLesson(lesson)
                                    } else {
                                        completedConceptIDs.insert(item.id)
                                    }
                                },
                                onToggleAudio: {
                                    soundManager.play(.confirm)
                                    let currentlySpeaking = narrator.activeCardID == item.id && narrator.isSpeaking
                                    if currentlySpeaking {
                                        isAudioEnabledByDefault = false
                                        narrator.stop()
                                    } else {
                                        isAudioEnabledByDefault = true
                                        speak(item)
                                    }
                                },
                                onReadFull: {
                                    soundManager.play(.tap)
                                    if let lesson = item.sourceLesson {
                                        viewModel.openLesson(lesson)
                                    }
                                }
                            )
                            .frame(width: geo.size.width, height: geo.size.height)
                            .containerRelativeFrame(.vertical)
                            .id(item.id)
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.paging)
                .scrollPosition(id: $visibleReelID)
                .id(selectedTopic)
                .onAppear {
                    let first = filteredReels.first
                    visibleReelID = first?.id
                    if isAudioEnabledByDefault, let first {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                            speak(first)
                        }
                    }
                }
                .onChange(of: visibleReelID) { _, newID in
                    guard isAudioEnabledByDefault,
                          let id = newID,
                          let item = filteredReels.first(where: { $0.id == id }) else { return }
                    speak(item)
                }
            }

            // Floating Sub-Topic Filter Strip
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(LearnReelTopic.allCases) { topic in
                        let selected = selectedTopic == topic
                        Button {
                            soundManager.play(.tap)
                            narrator.stop()
                            withAnimation(MotionManager.animation(.spring(response: 0.32, dampingFraction: 0.78), reduceMotion: reduceMotion)) {
                                selectedTopic = topic
                            }
                        } label: {
                            Text(topic.rawValue)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(selected ? BrandColors.navy : BrandColors.ivory)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(selected ? BrandColors.gold : Color.black.opacity(0.38))
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule().stroke(BrandColors.gold.opacity(selected ? 0.9 : 0.28), lineWidth: 1)
                                )
                        }
                        .buttonStyle(PressFeedbackButtonStyle())
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            }
        }
        .navigationTitle(languageManager.copy.learnTitle)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .sheet(item: $viewModel.activeLesson) { lesson in
            LessonDetailView(lesson: lesson, status: viewModel.status(for: lesson)) {
                soundManager.play(.success)
                viewModel.completeLesson(lesson)
            }
        }
        .onDisappear {
            narrator.stop()
        }
    }

    private func speak(_ item: LearnReelItem) {
        let script = "\(item.title). \(item.primaryText). \(item.visualStepTitle): \(item.visualStepBody). \(item.takeaway)"
        narrator.toggle(cardID: item.id, text: script, speechLocale: languageManager.selectedLanguage.speechLocale)
    }

    private func isItemCompleted(_ item: LearnReelItem) -> Bool {
        if let lesson = item.sourceLesson {
            return viewModel.status(for: lesson) == .completed
        }
        return completedConceptIDs.contains(item.id)
    }
}

// MARK: - Multi-Layer Animated Reel Card

private struct MultiLayerLearnReelCard: View {
    let item: LearnReelItem
    let index: Int
    let total: Int
    let isLiked: Bool
    let isCompleted: Bool
    let isNarrating: Bool
    let languageManager: LanguageManager
    let onToggleLike: () -> Void
    let onToggleComplete: () -> Void
    let onToggleAudio: () -> Void
    let onReadFull: () -> Void

    @State private var activeBeat = 0
    @State private var isAutoPlaying = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let lang = languageManager.selectedLanguage

        ZStack {
            // Layer 1: Deep Cinematic World Gradient (shifts subtly per scene!)
            LinearGradient(
                colors: gradientColors(for: item.world),
                startPoint: activeBeat == 1 ? .topTrailing : .topLeading,
                endPoint: activeBeat == 2 ? .bottomLeading : .bottomTrailing
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.8), value: activeBeat)

            // Layer 2: Continuous Ambient Gold Stardust & Ripple Field
            AmbientParticleFieldView(density: 24, accentColor: activeBeat == 2 ? BrandColors.positiveGreen : BrandColors.gold, showRipples: true)

            HStack(alignment: .bottom, spacing: 14) {
                VStack(alignment: .leading, spacing: 14) {
                    Spacer(minLength: 48)

                    // Top Story Progress Bars (3 scenes like Instagram Reels!)
                    HStack(spacing: 6) {
                        ForEach(0..<3, id: \.self) { seg in
                            Capsule()
                                .fill(seg <= activeBeat ? BrandColors.gold : Color.white.opacity(0.22))
                                .frame(height: 3.5)
                                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: activeBeat)
                        }
                    }

                    // Top Meta Badges
                    HStack {
                        StatusBadge("\(item.eyebrow) · \(index + 1)/\(total)", tone: .informational)
                        Spacer()
                        Button {
                            isAutoPlaying.toggle()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: isAutoPlaying ? "pause.fill" : "play.fill")
                                Text(item.badge)
                            }
                            .font(.caption.weight(.bold))
                            .foregroundStyle(BrandColors.gold)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.black.opacity(0.32))
                            .clipShape(Capsule())
                        }
                    }

                    // Layer 3: 3 DISTINCT Animated Vector Scenes inside EVERY Reel!
                    HStack {
                        Spacer()
                        sceneArtwork
                            .id(activeBeat)
                            .transition(.asymmetric(
                                insertion: .scale(scale: 0.84).combined(with: .opacity),
                                removal: .scale(scale: 1.08).combined(with: .opacity)
                            ))
                        Spacer()
                    }
                    .frame(height: 224)
                    .animation(MotionManager.animation(.spring(response: 0.45, dampingFraction: 0.78), reduceMotion: reduceMotion), value: activeBeat)

                    // Layer 4: Interactive 3-Beat Concept Timeline Strip
                    HStack(spacing: 8) {
                        beatPill(step: 0, label: "1. CONCEPT")
                        beatPill(step: 1, label: "2. EXAMPLE")
                        beatPill(step: 2, label: "3. RULE")
                    }

                    // Dynamic Scene Content — ACTUALLY switches per beat!
                    Group {
                        if activeBeat == 0 {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(item.title)
                                    .font(.system(size: 30, weight: .bold, design: .rounded))
                                    .foregroundStyle(BrandColors.ivory)
                                    .fixedSize(horizontal: false, vertical: true)

                                Text(item.primaryText)
                                    .font(.system(size: 17, weight: .medium))
                                    .foregroundStyle(BrandColors.ivory.opacity(0.92))
                                    .lineSpacing(5)
                            }
                        } else if activeBeat == 1 {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(item.visualStepTitle)
                                    .font(.caption.weight(.bold))
                                    .tracking(1.6)
                                    .foregroundStyle(BrandColors.gold)

                                Text(item.visualStepBody)
                                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                                    .foregroundStyle(BrandColors.ivory)
                                    .lineSpacing(5)
                            }
                            .padding(18)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.white.opacity(0.10))
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .moneyverseOrbitBorder(cornerRadius: 18, duration: 7, opacity: 0.5)
                        } else {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(spacing: 8) {
                                    Image(systemName: "sparkles")
                                        .foregroundStyle(BrandColors.gold)
                                        .moneyverseBreathing(minScale: 0.9, maxScale: 1.2, duration: 1.4)
                                    Text("GOLDEN RULE TO REMEMBER")
                                        .font(.caption.weight(.bold))
                                        .tracking(1.4)
                                        .foregroundStyle(BrandColors.gold)
                                }

                                Text(item.takeaway)
                                    .font(.system(size: 22, weight: .bold, design: .rounded))
                                    .foregroundStyle(BrandColors.ivory)
                                    .lineSpacing(5)
                            }
                            .padding(18)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(BrandColors.gold.opacity(0.16))
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .moneyverseShimmer(duration: 2.8, opacity: 0.24)
                        }
                    }
                    .frame(minHeight: 145, alignment: .topLeading)
                    .id("content.\(activeBeat)")
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
                    .animation(MotionManager.animation(.spring(response: 0.42, dampingFraction: 0.84), reduceMotion: reduceMotion), value: activeBeat)

                    // Swipe Hint
                    HStack(spacing: 6) {
                        Image(systemName: "chevron.up")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(BrandColors.ivory.opacity(0.6))
                            .moneyverseFloating(amplitude: 3, duration: 1.4)
                        Text(index < total - 1 ? languageManager.copy.swipeNext : ReelContentLocalizer.actionLabel("end", for: lang))
                            .font(.caption.weight(.medium))
                            .foregroundStyle(BrandColors.ivory.opacity(0.65))
                    }
                    .padding(.top, 2)
                }
                .padding(.vertical, 22)
                .padding(.leading, 22)
                .frame(maxWidth: .infinity, alignment: .leading)

                // Right-Side Reels Action Rail
                VStack(spacing: 22) {
                    railButton(
                        icon: isNarrating ? "speaker.wave.3.fill" : "speaker.wave.2.fill",
                        label: isNarrating ? languageManager.copy.stop : languageManager.copy.listen,
                        tint: isNarrating ? BrandColors.gold : BrandColors.ivory,
                        pulseActive: isNarrating,
                        action: onToggleAudio
                    )

                    railButton(
                        icon: isLiked ? "heart.fill" : "heart",
                        label: isLiked ? ReelContentLocalizer.actionLabel("saved", for: lang) : ReelContentLocalizer.actionLabel("save", for: lang),
                        tint: isLiked ? BrandColors.riskCoral : BrandColors.ivory,
                        pulseActive: false,
                        action: onToggleLike
                    )

                    railButton(
                        icon: isCompleted ? "checkmark.circle.fill" : "checkmark.circle",
                        label: isCompleted ? ReelContentLocalizer.actionLabel("done", for: lang) : ReelContentLocalizer.actionLabel("mark", for: lang),
                        tint: isCompleted ? BrandColors.positiveGreen : BrandColors.ivory,
                        pulseActive: false,
                        action: onToggleComplete
                    )

                    if item.sourceLesson != nil {
                        railButton(
                            icon: "book.fill",
                            label: ReelContentLocalizer.actionLabel("read", for: lang),
                            tint: BrandColors.gold,
                            pulseActive: false,
                            action: onReadFull
                        )
                    }
                }
                .padding(.trailing, 18)
                .padding(.bottom, 34)
            }
            .frame(maxWidth: 920)
        }
        .onAppear {
            guard !reduceMotion else { return }
            Task {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .milliseconds(3600))
                    if isAutoPlaying {
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                            activeBeat = (activeBeat + 1) % 3
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var sceneArtwork: some View {
        if activeBeat == 0 {
            ReelVectorArtworkView(id: item.id, world: item.world, index: index)
                .moneyverseFloating(amplitude: 5, duration: 3.0)
        } else if activeBeat == 1 {
            ZStack {
                ForEach(0..<3, id: \.self) { ring in
                    Circle()
                        .stroke(BrandColors.gold.opacity(0.28 - Double(ring) * 0.07), lineWidth: 2)
                        .frame(width: CGFloat(100 + ring * 44), height: CGFloat(100 + ring * 44))
                        .moneyverseBreathing(minScale: 0.92, maxScale: 1.08, duration: 1.8 + Double(ring) * 0.35)
                }
                Circle()
                    .fill(BrandColors.gold.opacity(0.18))
                    .frame(width: 108, height: 108)
                Image(systemName: "magnifyingglass.circle.fill")
                    .font(.system(size: 62, weight: .semibold))
                    .foregroundStyle(BrandColors.gold)
                    .moneyverseFloating(amplitude: 4, duration: 2.1)
            }
        } else {
            ZStack {
                Circle()
                    .stroke(BrandColors.positiveGreen.opacity(0.42), style: StrokeStyle(lineWidth: 3, dash: [10, 8]))
                    .frame(width: 184, height: 184)
                    .moneyverseOrbitBorder(cornerRadius: 999, duration: 5.5, opacity: 0.7)
                Circle()
                    .fill(BrandColors.positiveGreen.opacity(0.18))
                    .frame(width: 126, height: 126)
                    .moneyverseBreathing(minScale: 0.92, maxScale: 1.12, duration: 1.7)
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 66, weight: .semibold))
                    .foregroundStyle(BrandColors.positiveGreen)
                    .shadow(color: BrandColors.positiveGreen.opacity(0.55), radius: 14)
            }
        }
    }

    private func beatPill(step: Int, label: String) -> some View {
        let isActive = activeBeat == step
        return Button {
            withAnimation(MotionManager.animation(.spring(response: 0.38, dampingFraction: 0.8), reduceMotion: reduceMotion)) {
                activeBeat = step
            }
        } label: {
            Text(label)
                .font(.caption2.weight(.bold))
                .tracking(0.8)
                .foregroundStyle(isActive ? BrandColors.navy : BrandColors.ivory.opacity(0.75))
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(isActive ? BrandColors.gold : Color.white.opacity(0.10))
                .clipShape(Capsule())
                .scaleEffect(isActive ? 1.06 : 1.0)
        }
        .buttonStyle(PressFeedbackButtonStyle())
    }

    private func railButton(
        icon: String,
        label: String,
        tint: Color,
        pulseActive: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(tint)
                    .symbolEffect(.pulse, isActive: pulseActive)
                Text(label)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(BrandColors.ivory.opacity(0.88))
            }
        }
        .buttonStyle(PressFeedbackButtonStyle())
    }

    private func gradientColors(for world: WorldIdentifier) -> [Color] {
        switch world {
        case .detect: return [Color(hex: "101C30"), Color(hex: "2C1D3A"), Color(hex: "111D30")]
        case .grow: return [Color(hex: "0C2326"), Color(hex: "173B35"), Color(hex: "101C30")]
        case .ripple: return [Color(hex: "101C30"), Color(hex: "223552"), Color(hex: "141F33")]
        case .survive: return [BrandColors.navy, BrandColors.navyElevated]
        }
    }
}

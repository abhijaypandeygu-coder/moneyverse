import SwiftUI

/// Opening welcome experience inspired by clean editorial learning-journey cards:
/// Step 1: Animated concentric orbital rainbow arcs + "Thrilled to Join Your Learning Journey!"
///         with a draggable & tappable Slide-to-Continue pill button.
/// Step 2: Private, local on-device profile setup (Name, Job, Age, Goal, Income, Avatar).
public struct JourneyIntroCardView: View {
    private enum Step: Int {
        case intro = 0
        case profileSetup = 1
    }

    private let existingIdentity: LocalUserIdentity?
    private let isModalEdit: Bool
    private let soundManager: SoundManager?
    private let languageManager: LanguageManager?
    private let onComplete: (LocalUserIdentity) -> Void

    @State private var step: Step
    @State private var profilePage: Int = 0
    @State private var isShowingLanguagePicker = false
    @State private var nameText: String
    @State private var selectedJob: String
    @State private var customJob: String = ""
    @State private var selectedAgeGroup: String
    @State private var selectedGoal: String
    @State private var selectedIncome: String
    @State private var selectedAvatar: String
    @State private var arcAngle: Double = 0
    @State private var heroPopped = false
    @State private var cardVisible = false
    @State private var dragOffset: CGFloat = 0
    @State private var chevronPhase = 0

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dismiss) private var dismiss

    public init(
        existingIdentity: LocalUserIdentity? = nil,
        isModalEdit: Bool = false,
        soundManager: SoundManager? = nil,
        languageManager: LanguageManager? = nil,
        onComplete: @escaping (LocalUserIdentity) -> Void
    ) {
        self.existingIdentity = existingIdentity
        self.isModalEdit = isModalEdit
        self.soundManager = soundManager
        self.languageManager = languageManager
        self.onComplete = onComplete

        _step = State(initialValue: isModalEdit ? .profileSetup : .intro)
        _nameText = State(initialValue: existingIdentity?.displayName ?? "")
        let job = existingIdentity?.jobRole ?? "Student"
        if LocalUserIdentity.jobOptions.contains(job) {
            _selectedJob = State(initialValue: job)
        } else {
            _selectedJob = State(initialValue: "Other")
            _customJob = State(initialValue: job)
        }
        _selectedAgeGroup = State(initialValue: existingIdentity?.ageGroup ?? "18–24")
        _selectedGoal = State(initialValue: existingIdentity?.primaryGoal ?? "Build Emergency Fund")
        _selectedIncome = State(initialValue: existingIdentity?.monthlyIncomeRange ?? "Prefer not to say")
        _selectedAvatar = State(initialValue: existingIdentity?.avatarSymbol ?? "person.crop.circle.fill")
    }

    public var body: some View {
        ZStack {
            BrandColors.ivory.ignoresSafeArea()
            AmbientParticleFieldView(density: 22, accentColor: BrandColors.gold, showRipples: true)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                if step == .intro {
                    Spacer(minLength: 16)

                    if let languageManager {
                        Button {
                            soundManager?.play(.tap)
                            isShowingLanguagePicker = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "globe")
                                    .foregroundStyle(BrandColors.gold)
                                Text(languageManager.selectedLanguage.nativeName)
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(BrandColors.navy)
                                Image(systemName: "chevron.down")
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(BrandColors.navy.opacity(0.6))
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color.white)
                            .clipShape(Capsule())
                            .shadow(color: BrandColors.navy.opacity(0.08), radius: 8, y: 2)
                        }
                        .padding(.bottom, 10)
                    }

                    Text("MONEYVERSE")
                        .font(.caption.weight(.bold))
                        .tracking(4.5)
                        .foregroundStyle(BrandColors.navy.opacity(0.5))
                        .padding(.bottom, 12)
                } else {
                    Spacer(minLength: 12)
                }

                heroArcSection
                    .frame(maxWidth: .infinity)
                    .frame(height: step == .intro ? 350 : 200)
                    .padding(.bottom, step == .intro ? 28 : 16)
                    .animation(
                        MotionManager.animation(AnimationPresets.editorialEaseOut, reduceMotion: reduceMotion),
                        value: step
                    )

                bottomSheetCard

                Spacer(minLength: step == .intro ? 28 : 16)
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .sheet(isPresented: $isShowingLanguagePicker) {
            if let languageManager {
                LanguagePickerSheet(languageManager: languageManager)
            }
        }
        .onAppear {
            withAnimation(MotionManager.animation(.spring(response: 0.65, dampingFraction: 0.78), reduceMotion: reduceMotion)) {
                heroPopped = true
                cardVisible = true
            }
            guard !reduceMotion else { return }
            withAnimation(.linear(duration: 24).repeatForever(autoreverses: false)) {
                arcAngle = 360
            }
            Task {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .milliseconds(420))
                    withAnimation(.easeInOut(duration: 0.35)) {
                        chevronPhase = (chevronPhase + 1) % 3
                    }
                }
            }
        }
    }

    // MARK: - Top Hero with Animated Concentric Arcs

    private var heroArcSection: some View {
        ZStack {
            // Soft outer halo arcs inspired by MONEYVERSE palette
            arcRing(diameter: step == .intro ? 320 : 185, trimStart: 0.04, trimEnd: 0.42, lineWidth: 26, color: BrandColors.positiveGreen.opacity(0.65), rotation: arcAngle * 0.25)
            arcRing(diameter: step == .intro ? 320 : 185, trimStart: 0.56, trimEnd: 0.88, lineWidth: 26, color: BrandColors.riskCoral.opacity(0.62), rotation: -arcAngle * 0.18)

            arcRing(diameter: step == .intro ? 250 : 145, trimStart: 0.10, trimEnd: 0.48, lineWidth: 20, color: BrandColors.gold.opacity(0.75), rotation: -arcAngle * 0.32)
            arcRing(diameter: step == .intro ? 250 : 145, trimStart: 0.62, trimEnd: 0.94, lineWidth: 20, color: BrandColors.secondaryGold.opacity(0.45), rotation: arcAngle * 0.22)

            arcRing(diameter: step == .intro ? 186 : 108, trimStart: 0.0, trimEnd: 1.0, lineWidth: 10, color: BrandColors.navy.opacity(0.10), rotation: 0)

            // Centerpiece Avatar Circle
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [BrandColors.navy, Color(hex: "1C3152")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: step == .intro ? 132 : 82, height: step == .intro ? 132 : 82)
                    .shadow(color: BrandColors.navy.opacity(0.22), radius: 18, y: 8)
                    .moneyverseOrbitBorder(cornerRadius: 999, duration: 8, opacity: 0.55)

                Image(systemName: selectedAvatar)
                    .font(.system(size: step == .intro ? 56 : 34, weight: .semibold))
                    .foregroundStyle(BrandColors.gold)
                    .moneyverseBreathing(minScale: 0.95, maxScale: 1.05, duration: 2.8)
            }
            .scaleEffect(heroPopped ? 1.0 : 0.72)
            .opacity(heroPopped ? 1.0 : 0.0)
            .moneyverseFloating(amplitude: 4, duration: 3.4)
        }
        .padding(.top, 8)
    }

    private func arcRing(
        diameter: CGFloat,
        trimStart: CGFloat,
        trimEnd: CGFloat,
        lineWidth: CGFloat,
        color: Color,
        rotation: Double
    ) -> some View {
        Circle()
            .trim(from: trimStart, to: trimEnd)
            .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
            .frame(width: diameter, height: diameter)
            .rotationEffect(.degrees(reduceMotion ? 0 : rotation))
            .opacity(heroPopped ? 1 : 0)
            .scaleEffect(heroPopped ? 1 : 0.85)
    }

    // MARK: - Bottom Rounded Card

    private var bottomSheetCard: some View {
        VStack(spacing: 0) {
            if step == .intro {
                introContent
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .trailing)),
                        removal: .opacity.combined(with: .move(edge: .leading))
                    ))
            } else {
                profileSetupContent
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .trailing)),
                        removal: .opacity.combined(with: .move(edge: .leading))
                    ))
            }
        }
        .padding(.horizontal, 28)
        .padding(.top, 32)
        .padding(.bottom, 34)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 36, style: .continuous))
        .shadow(color: BrandColors.navy.opacity(0.08), radius: 24, y: 10)
        .offset(y: cardVisible || reduceMotion ? 0 : 48)
        .opacity(cardVisible ? 1 : 0)
    }

    // MARK: - Step 1: Thrilled to Join Your Learning Journey!

    private var introContent: some View {
        let copy = languageManager?.copy ?? LocalizedCopy(.english)
        return VStack(spacing: 18) {
            Text(copy.welcomeTitle)
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(BrandColors.navy)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .accessibilityAddTraits(.isHeader)

            Text("Excited to join your journey, making financial decisions clear, safe, and rewarding as we reach goals together.")
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(BrandColors.navy.opacity(0.65))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 8)

            HStack(spacing: 6) {
                Image(systemName: "lock.shield.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(BrandColors.positiveGreen)
                Text(copy.privateBadge)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(BrandColors.navy.opacity(0.65))
            }
            .padding(.top, 4)

            slideToContinueButton
                .padding(.top, 12)
        }
    }

    private var slideToContinueButton: some View {
        GeometryReader { geo in
            let maxDrag = max(120, geo.size.width - 76)
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(BrandColors.navy.opacity(0.08))

                // Progress gold tint while sliding
                Capsule()
                    .fill(BrandColors.gold.opacity(0.28))
                    .frame(width: min(geo.size.width, 72 + dragOffset))

                ZStack {
                    Text((languageManager?.copy ?? LocalizedCopy(.english)).continueButton)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(BrandColors.navy)

                    HStack {
                        Spacer()
                        HStack(spacing: 3) {
                            ForEach(0..<3, id: \.self) { index in
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(BrandColors.navy.opacity(chevronPhase == index ? 0.95 : 0.25))
                            }
                        }
                        .padding(.trailing, 22)
                    }
                }

                // Draggable circular checkmark thumb
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .shadow(color: BrandColors.navy.opacity(0.14), radius: 8, y: 2)
                    Image(systemName: "checkmark")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(BrandColors.navy)
                }
                .frame(width: 58, height: 58)
                .padding(5)
                .offset(x: dragOffset)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            dragOffset = min(max(0, value.translation.width), maxDrag)
                        }
                        .onEnded { _ in
                            if dragOffset > maxDrag * 0.55 {
                                advanceToProfileSetup()
                            } else {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
                                    dragOffset = 0
                                }
                            }
                        }
                )
            }
            .contentShape(Capsule())
            .onTapGesture {
                advanceToProfileSetup()
            }
        }
        .frame(height: 68)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Slide or tap to continue")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction {
            advanceToProfileSetup()
        }
    }

    private func advanceToProfileSetup() {
        soundManager?.play(.confirm)
        withAnimation(MotionManager.animation(.spring(response: 0.45, dampingFraction: 0.82), reduceMotion: reduceMotion)) {
            dragOffset = 0
            step = .profileSetup
        }
    }

    // MARK: - Step 2: One-Question-Per-Card Swipeable Local Profile Setup

    private let totalProfilePages = 5

    private var profileSetupContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header + progress dots
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(isModalEdit ? "Your Local Profile" : "Tell Us About You")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(BrandColors.navy)
                    Spacer()
                    Text("\(profilePage + 1) / \(totalProfilePages)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(BrandColors.gold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(BrandColors.navy)
                        .clipShape(Capsule())
                }

                // Animated horizontal progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(BrandColors.navy.opacity(0.08))
                        Capsule()
                            .fill(BrandColors.gold)
                            .frame(width: geo.size.width * CGFloat(profilePage + 1) / CGFloat(totalProfilePages))
                            .animation(
                                MotionManager.animation(.spring(response: 0.4, dampingFraction: 0.8), reduceMotion: reduceMotion),
                                value: profilePage
                            )
                    }
                }
                .frame(height: 6)

                Text("Fill one step & swipe → saved strictly on this device.")
                    .font(.caption)
                    .foregroundStyle(BrandColors.navy.opacity(0.6))
            }

            // Swipeable one-question-per-card pages
            TabView(selection: $profilePage) {
                nameAndAvatarPage.tag(0)
                jobRolePage.tag(1)
                ageGroupPage.tag(2)
                primaryGoalPage.tag(3)
                incomeAndFinishPage.tag(4)
            }
            #if os(iOS)
            .tabViewStyle(.page(indexDisplayMode: .never))
            #endif
            .frame(height: 250)
            .animation(
                MotionManager.animation(.spring(response: 0.42, dampingFraction: 0.84), reduceMotion: reduceMotion),
                value: profilePage
            )

            // Back / Next or Save controls
            HStack(spacing: 12) {
                if profilePage > 0 {
                    SecondaryButton("Back", systemImage: "chevron.left") {
                        soundManager?.play(.tap)
                        withAnimation(MotionManager.animation(.spring(response: 0.38, dampingFraction: 0.82), reduceMotion: reduceMotion)) {
                            profilePage -= 1
                        }
                    }
                    .frame(maxWidth: 130)
                } else if isModalEdit {
                    SecondaryButton("Cancel") {
                        dismiss()
                    }
                    .frame(maxWidth: 130)
                }

                if profilePage < totalProfilePages - 1 {
                    PrimaryButton(
                        "Next",
                        systemImage: "arrow.right",
                        style: .goldOnDark,
                        isEnabled: canAdvance(from: profilePage)
                    ) {
                        soundManager?.play(.confirm)
                        withAnimation(MotionManager.animation(.spring(response: 0.38, dampingFraction: 0.82), reduceMotion: reduceMotion)) {
                            profilePage += 1
                        }
                    }
                } else {
                    PrimaryButton(
                        isModalEdit ? "Save Profile" : "Start My Journey",
                        systemImage: "checkmark",
                        style: .goldOnDark,
                        isEnabled: canSave
                    ) {
                        saveAndContinue()
                    }
                }
            }
        }
    }

    private var nameAndAvatarPage: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                fieldLabel("Step 1 · Your Name")
                TextField("What should we call you?", text: $nameText)
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .textFieldStyle(.plain)
                    .padding(16)
                    .foregroundStyle(BrandColors.navy)
                    .background(BrandColors.ivory)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(BrandColors.navy.opacity(0.14), lineWidth: 1)
                    )
                    .accessibilityLabel("Your name")
            }

            VStack(alignment: .leading, spacing: 10) {
                fieldLabel("Choose Your Avatar")
                HStack(spacing: 12) {
                    ForEach(LocalUserIdentity.avatarOptions, id: \.self) { symbol in
                        let active = selectedAvatar == symbol
                        Button {
                            soundManager?.play(.tap)
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.65)) {
                                selectedAvatar = symbol
                            }
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(active ? BrandColors.navy : BrandColors.navy.opacity(0.06))
                                    .frame(width: 48, height: 48)
                                    .scaleEffect(active ? 1.08 : 1.0)
                                Image(systemName: symbol)
                                    .font(.title3.weight(.semibold))
                                    .foregroundStyle(active ? BrandColors.gold : BrandColors.navy.opacity(0.7))
                            }
                        }
                        .buttonStyle(PressFeedbackButtonStyle())
                        .accessibilityLabel(symbol)
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 8)
    }

    private var jobRolePage: some View {
        VStack(alignment: .leading, spacing: 14) {
            fieldLabel("Step 2 · What do you do?")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 126), spacing: 10)], spacing: 10) {
                ForEach(LocalUserIdentity.jobOptions, id: \.self) { job in
                    chipButton(title: job, isSelected: selectedJob == job) {
                        soundManager?.play(.tap)
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.72)) {
                            selectedJob = job
                        }
                    }
                }
            }
            if selectedJob == "Other" {
                TextField("Specify your role", text: $customJob)
                    .textFieldStyle(.plain)
                    .padding(14)
                    .foregroundStyle(BrandColors.navy)
                    .background(BrandColors.ivory)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 8)
    }

    private var ageGroupPage: some View {
        VStack(alignment: .leading, spacing: 14) {
            fieldLabel("Step 3 · Your Age Group")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 112), spacing: 10)], spacing: 10) {
                ForEach(LocalUserIdentity.ageGroupOptions, id: \.self) { age in
                    chipButton(title: age, isSelected: selectedAgeGroup == age) {
                        soundManager?.play(.tap)
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.72)) {
                            selectedAgeGroup = age
                        }
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 8)
    }

    private var primaryGoalPage: some View {
        VStack(alignment: .leading, spacing: 14) {
            fieldLabel("Step 4 · Primary Financial Goal")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 10)], spacing: 10) {
                ForEach(LocalUserIdentity.goalOptions, id: \.self) { goal in
                    chipButton(title: goal, isSelected: selectedGoal == goal) {
                        soundManager?.play(.tap)
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.72)) {
                            selectedGoal = goal
                        }
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 8)
    }

    private var incomeAndFinishPage: some View {
        VStack(alignment: .leading, spacing: 14) {
            fieldLabel("Step 5 · Monthly Income (Optional)")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: 10)], spacing: 10) {
                ForEach(LocalUserIdentity.incomeRangeOptions, id: \.self) { range in
                    chipButton(title: range, isSelected: selectedIncome == range) {
                        soundManager?.play(.tap)
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.72)) {
                            selectedIncome = range
                        }
                    }
                }
            }
            HStack(spacing: 6) {
                Image(systemName: "lock.shield.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(BrandColors.positiveGreen)
                Text("Private to this device · Person 2 gets their own profile.")
                    .font(.caption)
                    .foregroundStyle(BrandColors.navy.opacity(0.65))
            }
            .padding(.top, 4)
            Spacer(minLength: 0)
        }
        .padding(.top, 8)
    }

    private func canAdvance(from page: Int) -> Bool {
        if page == 0 {
            return canSave
        }
        return true
    }

    private var canSave: Bool {
        !nameText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func fieldLabel(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.caption.weight(.bold))
            .tracking(1.0)
            .foregroundStyle(BrandColors.navy.opacity(0.55))
    }

    private func chipButton(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(isSelected ? BrandColors.gold : BrandColors.navy)
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .frame(maxWidth: .infinity)
                .background(isSelected ? BrandColors.navy : BrandColors.ivory)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? BrandColors.gold : BrandColors.navy.opacity(0.14), lineWidth: 1)
                )
        }
        .buttonStyle(PressFeedbackButtonStyle())
    }

    private func saveAndContinue() {
        soundManager?.play(.levelComplete)
        let resolvedJob = selectedJob == "Other"
            ? (customJob.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Other" : customJob)
            : selectedJob

        let identity = LocalUserIdentity(
            id: existingIdentity?.id ?? UUID(),
            displayName: nameText,
            jobRole: resolvedJob,
            ageGroup: selectedAgeGroup,
            primaryGoal: selectedGoal,
            monthlyIncomeRange: selectedIncome,
            avatarSymbol: selectedAvatar,
            createdAt: existingIdentity?.createdAt ?? Date(),
            updatedAt: Date()
        )
        onComplete(identity)
        if isModalEdit {
            dismiss()
        }
    }
}

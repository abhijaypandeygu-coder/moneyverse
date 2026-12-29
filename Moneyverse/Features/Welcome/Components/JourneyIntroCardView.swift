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
    private let onComplete: (LocalUserIdentity) -> Void

    @State private var step: Step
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
        onComplete: @escaping (LocalUserIdentity) -> Void
    ) {
        self.existingIdentity = existingIdentity
        self.isModalEdit = isModalEdit
        self.soundManager = soundManager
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
                    Spacer(minLength: 24)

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
        VStack(spacing: 18) {
            Text("Thrilled to Join\nYour Learning\nJourney!")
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
                Text("Private to this device · Saved locally")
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
                    Text("Continue")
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

    // MARK: - Step 2: Local On-Device Profile Setup

    private var profileSetupContent: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(isModalEdit ? "Your Local Profile" : "Tell Us About You")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(BrandColors.navy)
                    Text("Saved only on this device. Anyone using their own device keeps their own separate info.")
                        .font(.footnote)
                        .foregroundStyle(BrandColors.navy.opacity(0.65))
                }

                // Avatar Picker
                VStack(alignment: .leading, spacing: 8) {
                    fieldLabel("Choose Avatar")
                    HStack(spacing: 10) {
                        ForEach(LocalUserIdentity.avatarOptions, id: \.self) { symbol in
                            let active = selectedAvatar == symbol
                            Button {
                                soundManager?.play(.tap)
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedAvatar = symbol
                                }
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(active ? BrandColors.navy : BrandColors.navy.opacity(0.06))
                                        .frame(width: 44, height: 44)
                                    Image(systemName: symbol)
                                        .font(.body.weight(.semibold))
                                        .foregroundStyle(active ? BrandColors.gold : BrandColors.navy.opacity(0.7))
                                }
                            }
                            .buttonStyle(PressFeedbackButtonStyle())
                            .accessibilityLabel(symbol)
                        }
                    }
                }

                // Name
                VStack(alignment: .leading, spacing: 6) {
                    fieldLabel("Your Name")
                    TextField("Enter your name", text: $nameText)
                        .textFieldStyle(.plain)
                        .padding(14)
                        .foregroundStyle(BrandColors.navy)
                        .background(BrandColors.ivory)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(BrandColors.navy.opacity(0.14), lineWidth: 1)
                        )
                        .accessibilityLabel("Your name")
                }

                // Job / Role
                VStack(alignment: .leading, spacing: 8) {
                    fieldLabel("Job / Role")
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 112), spacing: 8)], spacing: 8) {
                        ForEach(LocalUserIdentity.jobOptions, id: \.self) { job in
                            chipButton(title: job, isSelected: selectedJob == job) {
                                soundManager?.play(.tap)
                                selectedJob = job
                            }
                        }
                    }
                    if selectedJob == "Other" {
                        TextField("Specify your role", text: $customJob)
                            .textFieldStyle(.plain)
                            .padding(12)
                            .foregroundStyle(BrandColors.navy)
                            .background(BrandColors.ivory)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                }

                // Age Group
                VStack(alignment: .leading, spacing: 8) {
                    fieldLabel("Age Group")
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(LocalUserIdentity.ageGroupOptions, id: \.self) { age in
                                chipButton(title: age, isSelected: selectedAgeGroup == age) {
                                    soundManager?.play(.tap)
                                    selectedAgeGroup = age
                                }
                            }
                        }
                    }
                }

                // Primary Goal
                VStack(alignment: .leading, spacing: 8) {
                    fieldLabel("Primary Financial Goal")
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(LocalUserIdentity.goalOptions, id: \.self) { goal in
                                chipButton(title: goal, isSelected: selectedGoal == goal) {
                                    soundManager?.play(.tap)
                                    selectedGoal = goal
                                }
                            }
                        }
                    }
                }

                // Optional Income Range
                VStack(alignment: .leading, spacing: 8) {
                    fieldLabel("Monthly Income (Optional)")
                    Picker("Monthly Income", selection: $selectedIncome) {
                        ForEach(LocalUserIdentity.incomeRangeOptions, id: \.self) { range in
                            Text(range).tag(range)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(BrandColors.navy)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(BrandColors.ivory)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                PrimaryButton(
                    isModalEdit ? "Save Profile Locally" : "Start My Journey",
                    systemImage: "arrow.right",
                    style: .goldOnDark,
                    isEnabled: canSave
                ) {
                    saveAndContinue()
                }
                .padding(.top, 6)

                if isModalEdit {
                    Button("Cancel") {
                        dismiss()
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(BrandColors.navy.opacity(0.6))
                    .frame(maxWidth: .infinity, minHeight: 44)
                }
            }
            .padding(.bottom, 8)
        }
        .frame(maxHeight: 470)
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

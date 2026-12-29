import Charts
import SwiftUI

/// Redesigned MY BUDGET experience inspired by modern student-friendly finance trackers:
/// - Greeting header + tappable avatar
/// - Dark navy "Money left this month" hero card with progress bar
/// - Interactive Swift Charts Donut Spending Overview with % legend
/// - Quick "Savings Goal" & "Can I afford it?" cards
/// - Segmented tabs for Overview / Categories
/// - Rich Add Expense sheet (big ₹ input, category badge, date, payment method, quick tip)
/// - Live synced with Dashboard Available Cash, Net Worth & Stability.
public struct PersonalBudgetView: View {
    private enum BudgetTab: String, CaseIterable, Identifiable {
        case overview = "Overview"
        case categories = "Categories"
        var id: String { rawValue }
    }

    private let coordinator: AppCoordinator
    private let soundManager: SoundManager
    private let storage: PersonalBudgetStorage

    @State private var snapshot: PersonalBudgetSnapshot
    @State private var activeTab: BudgetTab = .overview
    @State private var selectedGroupFilter: String = "All"
    @State private var isShowingEditBudget = false
    @State private var isShowingAddExpense = false
    @State private var isShowingAffordCheck = false

    public init(coordinator: AppCoordinator) {
        let store = PersonalBudgetStorage()
        self.coordinator = coordinator
        self.storage = store
        self.soundManager = coordinator.dependencies.soundManager
        self._snapshot = State(initialValue: store.load())
    }

    private var userName: String {
        let name = coordinator.localIdentity?.displayName ?? coordinator.financialStore.profile.displayName
        return name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Friend" : name
    }

    private var avatarSymbol: String {
        coordinator.localIdentity?.avatarSymbol ?? "person.crop.circle.fill"
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                greetingHeader
                    .moneyverseAppear(delay: 0.00)

                Picker("View", selection: $activeTab) {
                    ForEach(BudgetTab.allCases) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)

                if activeTab == .overview {
                    moneyLeftHeroCard
                        .moneyverseAppear(delay: 0.04)

                    quickActionCards
                        .moneyverseAppear(delay: 0.08)

                    spendingDonutCard
                        .moneyverseAppear(delay: 0.12)

                    expenseHistorySection
                        .moneyverseAppear(delay: 0.16)
                } else {
                    categoriesSection
                        .moneyverseAppear(delay: 0.04)
                }
            }
            .padding(20)
            .frame(maxWidth: 900)
            .frame(maxWidth: .infinity)
        }
        .moneyverseBackground(.dashboard)
        .navigationTitle(coordinator.dependencies.languageManager.copy.myBudgetTitle)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button {
                    soundManager.play(.tap)
                    isShowingAddExpense = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(SemanticColors.accent)
                }
                .accessibilityLabel("Add Expense")
            }
        }
        .sheet(isPresented: $isShowingEditBudget) {
            EditBudgetSheet(currentBudget: snapshot.monthlyBudget) { newBudget in
                soundManager.play(.confirm)
                snapshot.monthlyBudget = newBudget
                persistAndSyncDashboard()
            }
        }
        .sheet(isPresented: $isShowingAddExpense) {
            AddExpenseSheet { entry in
                soundManager.play(.coinTransfer)
                snapshot.expenses.insert(entry, at: 0)
                persistAndSyncDashboard()
            }
        }
        .sheet(isPresented: $isShowingAffordCheck) {
            CanIAffordSheet(remaining: snapshot.remaining)
        }
    }

    // MARK: - Greeting Header

    private var greetingHeader: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(coordinator.dependencies.languageManager.copy.greeting(name: userName))
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(SemanticColors.textPrimary)
                Text(snapshot.isOverBudget ? "Heads up — you're over budget." : "You're doing great this month!")
                    .moneyverseTypography(.bodySecondary)
                    .foregroundStyle(SemanticColors.textSecondary)
            }
            Spacer()
            Button {
                soundManager.play(.tap)
                isShowingEditBudget = true
            } label: {
                ZStack {
                    Circle()
                        .fill(BrandColors.navy)
                        .frame(width: 48, height: 48)
                        .moneyverseOrbitBorder(cornerRadius: 999, duration: 9, opacity: 0.45)
                    Image(systemName: avatarSymbol)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(BrandColors.gold)
                }
            }
            .buttonStyle(PressFeedbackButtonStyle())
            .accessibilityLabel("Edit Budget")
        }
    }

    // MARK: - Hero Card

    private var moneyLeftHeroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(coordinator.dependencies.languageManager.copy.moneyLeftThisMonth)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(BrandColors.ivory.opacity(0.72))
                    Text(snapshot.remaining.formatted())
                        .font(.system(size: 38, weight: .bold, design: .rounded))
                        .foregroundStyle(snapshot.isOverBudget ? BrandColors.riskCoral : BrandColors.ivory)
                        .contentTransition(.numericText())
                    Text("of \(snapshot.monthlyBudget.formatted()) budgeted")
                        .font(.caption)
                        .foregroundStyle(BrandColors.ivory.opacity(0.65))
                }
                Spacer()
                Button {
                    soundManager.play(.tap)
                    isShowingEditBudget = true
                } label: {
                    ZStack {
                        Circle()
                            .fill(BrandColors.positiveGreen.opacity(0.22))
                            .frame(width: 42, height: 42)
                        Image(systemName: "slider.horizontal.3")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(BrandColors.positiveGreen)
                    }
                }
                .accessibilityLabel("Edit Monthly Budget")
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.14))
                    Capsule()
                        .fill(snapshot.isOverBudget ? BrandColors.riskCoral : BrandColors.positiveGreen)
                        .frame(width: geo.size.width * CGFloat(snapshot.spentFraction))
                        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: snapshot.spentFraction)
                }
            }
            .frame(height: 8)
        }
        .padding(22)
        .background(
            LinearGradient(
                colors: [BrandColors.navy, BrandColors.navyElevated],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .moneyverseShimmer(duration: 4.6, opacity: 0.14)
        .shadow(color: BrandColors.navy.opacity(0.18), radius: 14, y: 6)
    }

    // MARK: - Quick Cards (Savings Goal + Can I afford it?)

    private var quickActionCards: some View {
        HStack(spacing: 12) {
            Button {
                soundManager.play(.tap)
                isShowingAddExpense = true
            } label: {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(coordinator.dependencies.languageManager.copy.addExpense)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(BrandColors.navy)
                        Spacer()
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(BrandColors.positiveGreen)
                    }
                    Text("\(snapshot.expenses.count) recorded this month")
                        .font(.caption)
                        .foregroundStyle(BrandColors.navy.opacity(0.7))
                    Spacer(minLength: 2)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(BrandColors.positiveGreen.opacity(0.18))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .buttonStyle(PressFeedbackButtonStyle())

            Button {
                soundManager.play(.tap)
                isShowingAffordCheck = true
            } label: {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(coordinator.dependencies.languageManager.copy.canIAffordIt)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(BrandColors.navy)
                        Spacer()
                        Image(systemName: "arrow.right.circle.fill")
                            .foregroundStyle(BrandColors.gold)
                    }
                    Text("Check before you spend")
                        .font(.caption)
                        .foregroundStyle(BrandColors.navy.opacity(0.7))
                    Spacer(minLength: 2)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(BrandColors.gold.opacity(0.20))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .buttonStyle(PressFeedbackButtonStyle())
        }
    }

    // MARK: - Donut Spending Overview

    private var spendingDonutCard: some View {
        StandardCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(coordinator.dependencies.languageManager.copy.spendingOverview)
                        .moneyverseTypography(.cardTitle)
                        .foregroundStyle(SemanticColors.textPrimary)
                    Spacer()
                    Text("This month")
                        .font(FontStyles.caption)
                        .foregroundStyle(SemanticColors.textSecondary)
                }

                if snapshot.totalsByCategory.isEmpty {
                    Text("Add an expense to see your spending donut chart & percentages.")
                        .moneyverseTypography(.bodySecondary)
                        .foregroundStyle(SemanticColors.textSecondary)
                } else {
                    HStack(spacing: 20) {
                        ZStack {
                            Chart(snapshot.totalsByCategory) { item in
                                SectorMark(
                                    angle: .value("Spent", Double(item.total.minorUnits) / 100.0),
                                    innerRadius: .ratio(0.62),
                                    angularInset: 2
                                )
                                .cornerRadius(4)
                                .foregroundStyle(color(for: item.category))
                            }
                            .frame(width: 150, height: 150)

                            VStack(spacing: 1) {
                                Text(snapshot.totalSpent.formatted())
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(SemanticColors.textPrimary)
                                Text("spent")
                                    .font(.caption2)
                                    .foregroundStyle(SemanticColors.textSecondary)
                            }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(snapshot.totalsByCategory) { item in
                                let pct = snapshot.totalSpent.isPositive
                                    ? Int((Double(item.total.minorUnits) / Double(snapshot.totalSpent.minorUnits) * 100).rounded())
                                    : 0
                                HStack(spacing: 8) {
                                    Circle()
                                        .fill(color(for: item.category))
                                        .frame(width: 8, height: 8)
                                    Text(item.category.rawValue)
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(SemanticColors.textPrimary)
                                    Spacer()
                                    Text("\(pct)%")
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(SemanticColors.textSecondary)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Categories Tab

    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(["All", "Essentials", "Daily Life", "Fun"], id: \.self) { group in
                        let selected = selectedGroupFilter == group
                        Button {
                            soundManager.play(.tap)
                            selectedGroupFilter = group
                        } label: {
                            Text(group)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(selected ? BrandColors.ivory : SemanticColors.textPrimary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(selected ? BrandColors.navy : SemanticColors.surface)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(SemanticColors.border, lineWidth: 1))
                        }
                        .buttonStyle(PressFeedbackButtonStyle())
                    }
                }
            }

            let filtered = PersonalExpenseCategory.allCases.filter {
                selectedGroupFilter == "All" || $0.group == selectedGroupFilter
            }

            ForEach(filtered) { cat in
                let spent = snapshot.totalsByCategory.first(where: { $0.category == cat })?.total ?? .zeroINR
                let frac = snapshot.monthlyBudget.isPositive
                    ? min(1.0, Double(spent.minorUnits) / Double(snapshot.monthlyBudget.minorUnits))
                    : 0.0

                StandardCard(padding: 14) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(color(for: cat).opacity(0.18))
                                    .frame(width: 40, height: 40)
                                Image(systemName: cat.systemImage)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(color(for: cat))
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(cat.rawValue)
                                    .moneyverseTypography(.cardTitle)
                                    .foregroundStyle(SemanticColors.textPrimary)
                                Text(cat.group)
                                    .font(FontStyles.caption)
                                    .foregroundStyle(SemanticColors.textSecondary)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(spent.formatted())
                                    .moneyverseTypography(.currencyLineItem)
                                    .foregroundStyle(SemanticColors.textPrimary)
                                Text("of \(snapshot.monthlyBudget.formatted())")
                                    .font(.caption2)
                                    .foregroundStyle(SemanticColors.textTertiary)
                            }
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(SemanticColors.surfaceMuted)
                                Capsule()
                                    .fill(color(for: cat))
                                    .frame(width: geo.size.width * CGFloat(frac))
                            }
                        }
                        .frame(height: 6)
                    }
                }
            }
        }
    }

    // MARK: - Recent Expenses List

    private var expenseHistorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(coordinator.dependencies.languageManager.copy.recentExpenses, eyebrow: "\(snapshot.expenses.count) recorded")

            if snapshot.expenses.isEmpty {
                InformationCard(
                    title: "No Expenses Yet",
                    message: "Tap Add Expense to record your own spending. Everything stays saved privately on this device."
                )
            } else {
                ForEach(snapshot.expenses) { entry in
                    StandardCard(padding: 14) {
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(color(for: entry.category).opacity(0.16))
                                    .frame(width: 40, height: 40)
                                Image(systemName: entry.category.systemImage)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(color(for: entry.category))
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(entry.title)
                                    .moneyverseTypography(.cardTitle)
                                    .foregroundStyle(SemanticColors.textPrimary)
                                Text("\(entry.category.rawValue) · \(entry.paymentMethod) · \(entry.date.formatted(date: .abbreviated, time: .omitted))")
                                    .font(FontStyles.caption)
                                    .foregroundStyle(SemanticColors.textSecondary)
                                if !entry.note.isEmpty {
                                    Text(entry.note)
                                        .font(FontStyles.caption)
                                        .foregroundStyle(SemanticColors.textTertiary)
                                }
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 6) {
                                Text("-\(entry.amount.formatted())")
                                    .moneyverseTypography(.currencyLineItem)
                                    .foregroundStyle(SemanticColors.negative)
                                Button {
                                    soundManager.play(.tap)
                                    snapshot.expenses.removeAll { $0.id == entry.id }
                                    persistAndSyncDashboard()
                                } label: {
                                    Image(systemName: "trash")
                                        .font(.caption)
                                        .foregroundStyle(SemanticColors.textTertiary)
                                }
                                .accessibilityLabel("Delete \(entry.title)")
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Helpers

    private func color(for category: PersonalExpenseCategory) -> Color {
        switch category {
        case .food: return BrandColors.gold
        case .housing: return BrandColors.navy
        case .transport: return BrandColors.positiveGreen
        case .utilities: return Color(hex: "6B9BD1")
        case .shopping: return BrandColors.riskCoral
        case .health: return Color(hex: "5BA89B")
        case .entertainment: return Color(hex: "9B87D4")
        case .other: return BrandColors.secondaryGold
        }
    }

    private func persistAndSyncDashboard() {
        storage.save(snapshot)
        let remainingCash = Money(minorUnits: max(0, snapshot.remaining.minorUnits))
        let totalSpent = snapshot.totalSpent
        let budget = snapshot.monthlyBudget

        coordinator.financialStore.applyProfileUpdate { profile in
            profile.financialState.previousAvailableCash = profile.financialState.availableCash
            profile.financialState.availableCash = remainingCash
            profile.financialState.income = budget
            profile.financialState.expenses = totalSpent
            profile.financialState.updatedAt = Date()
        }
    }
}

// MARK: - Edit Budget Sheet

private struct EditBudgetSheet: View {
    let onSave: (Money) -> Void
    @State private var budgetRupeesText: String
    @Environment(\.dismiss) private var dismiss

    init(currentBudget: Money, onSave: @escaping (Money) -> Void) {
        self.onSave = onSave
        let whole = currentBudget.minorUnits / 100
        _budgetRupeesText = State(initialValue: whole > 0 ? "\(whole)" : "")
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                Text("Set Your Monthly Budget (₹)")
                    .moneyverseTypography(.sectionHeading)

                TextField("e.g. 15000", text: $budgetRupeesText)
                    #if os(iOS)
                    .keyboardType(.numberPad)
                    #endif
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .padding(18)
                    .background(SemanticColors.surfaceMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                HStack(spacing: 8) {
                    ForEach([5_000, 10_000, 20_000, 50_000], id: \.self) { preset in
                        Button("₹\(preset / 1_000)k") {
                            budgetRupeesText = "\(preset)"
                        }
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(SemanticColors.surface)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(SemanticColors.border, lineWidth: 1))
                    }
                }

                Spacer()

                PrimaryButton("Save Budget", systemImage: "checkmark", style: .goldOnDark, isEnabled: parsedBudget != nil) {
                    if let parsedBudget {
                        onSave(parsedBudget)
                        dismiss()
                    }
                }
            }
            .padding(24)
            .moneyverseBackground(.dashboard)
            .navigationTitle("Edit Budget")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private var parsedBudget: Money? {
        let cleaned = budgetRupeesText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let value = Int64(cleaned), value >= 0 else { return nil }
        return Money(rupees: value)
    }
}

// MARK: - Add Expense Sheet

private struct AddExpenseSheet: View {
    let onAdd: (PersonalExpenseEntry) -> Void
    @State private var title: String = ""
    @State private var amountText: String = ""
    @State private var category: PersonalExpenseCategory = .food
    @State private var paymentMethod: String = "UPI"
    @State private var note: String = ""
    @State private var date: Date = Date()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text("₹")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundStyle(SemanticColors.accent)
                        TextField("0.00", text: $amountText)
                            #if os(iOS)
                            .keyboardType(.decimalPad)
                            #endif
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 220)
                    }
                    .padding(.vertical, 8)

                    HStack {
                        Image(systemName: category.systemImage)
                            .foregroundStyle(SemanticColors.accent)
                        Picker("Category", selection: $category) {
                            ForEach(PersonalExpenseCategory.allCases) { item in
                                Text(item.rawValue).tag(item)
                            }
                        }
                        .pickerStyle(.menu)
                        Spacer()
                    }
                    .padding(14)
                    .background(SemanticColors.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                    TextField("What did you spend on?", text: $title)
                        .padding(14)
                        .background(SemanticColors.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                    HStack {
                        Image(systemName: "calendar")
                            .foregroundStyle(SemanticColors.textSecondary)
                        DatePicker("Date", selection: $date, displayedComponents: .date)
                            .tint(SemanticColors.accent)
                    }
                    .padding(14)
                    .background(SemanticColors.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                    HStack {
                        Image(systemName: "creditcard.fill")
                            .foregroundStyle(SemanticColors.textSecondary)
                        Picker("Payment Method", selection: $paymentMethod) {
                            ForEach(PersonalExpenseEntry.paymentMethods, id: \.self) { method in
                                Text(method).tag(method)
                            }
                        }
                        .pickerStyle(.menu)
                        Spacer()
                    }
                    .padding(14)
                    .background(SemanticColors.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                    TextField("Add note (optional)", text: $note)
                        .padding(14)
                        .background(SemanticColors.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                    PrimaryButton("Save Expense", systemImage: "checkmark", style: .goldOnDark, isEnabled: canSubmit) {
                        if let amount = parsedMoney {
                            onAdd(PersonalExpenseEntry(
                                title: title,
                                category: category,
                                amount: amount,
                                date: date,
                                paymentMethod: paymentMethod,
                                note: note
                            ))
                            dismiss()
                        }
                    }

                    StandardCard(padding: 14) {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "lightbulb.fill")
                                .foregroundStyle(SemanticColors.accent)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Quick tip:")
                                    .font(.caption.weight(.bold))
                                Text("Small expenses add up! Keep track of your daily spending to stay on budget.")
                                    .font(.caption)
                                    .foregroundStyle(SemanticColors.textSecondary)
                            }
                        }
                    }
                }
                .padding(22)
            }
            .moneyverseBackground(.dashboard)
            .navigationTitle("Add Expense")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private var parsedMoney: Money? {
        let cleaned = amountText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let decimal = Decimal(string: cleaned), decimal > 0 else { return nil }
        let minor = NSDecimalNumber(decimal: decimal * 100).rounding(accordingToBehavior: nil).int64Value
        guard minor > 0 else { return nil }
        return Money(minorUnits: minor)
    }

    private var canSubmit: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && parsedMoney != nil
    }
}

// MARK: - Can I Afford It? Sheet

private struct CanIAffordSheet: View {
    let remaining: Money
    @State private var itemCostText: String = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                Text("Check before you spend")
                    .moneyverseTypography(.sectionHeading)
                Text("You currently have \(remaining.formatted()) left this month.")
                    .moneyverseTypography(.bodySecondary)
                    .foregroundStyle(SemanticColors.textSecondary)

                TextField("Item cost in ₹ (e.g. 1200)", text: $itemCostText)
                    #if os(iOS)
                    .keyboardType(.decimalPad)
                    #endif
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .padding(16)
                    .background(SemanticColors.surfaceMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                if let cost = parsedCost {
                    let after = remaining - cost
                    StandardCard(borderColor: after.isNegative ? SemanticColors.negative : SemanticColors.positive) {
                        VStack(alignment: .leading, spacing: 8) {
                            if after.isNegative {
                                RiskBadge("Over Budget")
                                Text("This would push you \(Money(minorUnits: abs(after.minorUnits)).formatted()) over your monthly budget.")
                                    .moneyverseTypography(.bodyPrimary)
                            } else {
                                SuccessBadge("Affordable")
                                Text("You'll still have \(after.formatted()) left this month.")
                                    .moneyverseTypography(.bodyPrimary)
                            }
                        }
                    }
                }
                Spacer()
            }
            .padding(24)
            .moneyverseBackground(.dashboard)
            .navigationTitle("Can I Afford It?")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var parsedCost: Money? {
        let cleaned = itemCostText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let decimal = Decimal(string: cleaned), decimal > 0 else { return nil }
        let minor = NSDecimalNumber(decimal: decimal * 100).rounding(accordingToBehavior: nil).int64Value
        return minor > 0 ? Money(minorUnits: minor) : nil
    }
}

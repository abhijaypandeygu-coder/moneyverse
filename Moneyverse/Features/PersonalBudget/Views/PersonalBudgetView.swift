import Charts
import SwiftUI

/// Interactive screen where users set their own monthly budget and add/track their own expenses.
/// Saved strictly on the local device with exact integer-paise `Money` math.
public struct PersonalBudgetView: View {
    private let coordinator: AppCoordinator
    private let soundManager: SoundManager
    private let storage: PersonalBudgetStorage

    @State private var snapshot: PersonalBudgetSnapshot
    @State private var isShowingEditBudget = false
    @State private var isShowingAddExpense = false

    public init(coordinator: AppCoordinator) {
        let store = PersonalBudgetStorage()
        self.coordinator = coordinator
        self.storage = store
        self.soundManager = coordinator.dependencies.soundManager
        self._snapshot = State(initialValue: store.load())
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                overviewCard
                    .moneyverseAppear(delay: 0.00)

                HStack(spacing: 12) {
                    PrimaryButton("Add Expense", systemImage: "plus.circle.fill", style: .goldOnDark) {
                        soundManager.play(.tap)
                        isShowingAddExpense = true
                    }
                    SecondaryButton("Edit Budget", systemImage: "slider.horizontal.3") {
                        soundManager.play(.tap)
                        isShowingEditBudget = true
                    }
                    .frame(maxWidth: 165)
                }
                .moneyverseAppear(delay: 0.06)

                if !snapshot.totalsByCategory.isEmpty {
                    categoryBreakdownCard
                        .moneyverseAppear(delay: 0.12)
                }

                expenseHistorySection
                    .moneyverseAppear(delay: 0.16)
            }
            .padding(20)
            .frame(maxWidth: 900)
            .frame(maxWidth: .infinity)
        }
        .moneyverseBackground(.dashboard)
        .navigationTitle("MY BUDGET")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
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
    }

    /// Saves the local budget/expense snapshot and immediately syncs Dashboard
    /// Available Cash, Net Worth, Income, Expenses, and Stability.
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

    private var overviewCard: some View {
        ElevatedCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    CategoryLabel("My Personal Budget · On Device", systemImage: "lock.shield.fill")
                    Spacer()
                    if snapshot.isOverBudget {
                        RiskBadge("Over Budget")
                    } else {
                        SuccessBadge("On Track")
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("REMAINING")
                        .font(FontStyles.caption)
                        .foregroundStyle(SemanticColors.textSecondary)
                    Text(snapshot.remaining.formatted())
                        .moneyverseTypography(.balanceLarge)
                        .foregroundStyle(snapshot.isOverBudget ? SemanticColors.negative : SemanticColors.textPrimary)
                        .contentTransition(.numericText())
                }

                LinearProgressBar(
                    progress: snapshot.spentFraction,
                    label: "Budget Used"
                )

                Divider().overlay(SemanticColors.divider)

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Monthly Budget")
                            .font(FontStyles.caption)
                            .foregroundStyle(SemanticColors.textSecondary)
                        Text(snapshot.monthlyBudget.formatted())
                            .moneyverseTypography(.cardTitle)
                            .foregroundStyle(SemanticColors.textPrimary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Total Spent")
                            .font(FontStyles.caption)
                            .foregroundStyle(SemanticColors.textSecondary)
                        Text(snapshot.totalSpent.formatted())
                            .moneyverseTypography(.cardTitle)
                            .foregroundStyle(snapshot.isOverBudget ? SemanticColors.negative : SemanticColors.accent)
                    }
                }
            }
        }
        .moneyverseShimmer(duration: 4.5, opacity: 0.14)
    }

    private var categoryBreakdownCard: some View {
        StandardCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Spending by Category")
                    .moneyverseTypography(.cardTitle)
                    .foregroundStyle(SemanticColors.textPrimary)

                Chart(snapshot.totalsByCategory) { item in
                    BarMark(
                        x: .value("Category", item.category.rawValue),
                        y: .value("Amount", Double(item.total.minorUnits) / 100.0)
                    )
                    .foregroundStyle(SemanticColors.accent)
                    .cornerRadius(6)
                }
                .frame(height: 180)
                .accessibilityLabel("Bar chart showing your personal spending grouped by category.")
            }
        }
    }

    private var expenseHistorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("My Expenses", eyebrow: "\(snapshot.expenses.count) recorded")

            if snapshot.expenses.isEmpty {
                InformationCard(
                    title: "No Expenses Added Yet",
                    message: "Tap Add Expense to record your own spending. Everything stays saved privately on this device."
                )
            } else {
                ForEach(snapshot.expenses) { entry in
                    StandardCard(padding: 14) {
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(SemanticColors.accent.opacity(0.14))
                                    .frame(width: 40, height: 40)
                                Image(systemName: entry.category.systemImage)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(SemanticColors.accent)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(entry.title)
                                    .moneyverseTypography(.cardTitle)
                                    .foregroundStyle(SemanticColors.textPrimary)
                                Text("\(entry.category.rawValue) · \(entry.date.formatted(date: .abbreviated, time: .omitted))")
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
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .padding(16)
                    .background(SemanticColors.surfaceMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                HStack(spacing: 8) {
                    ForEach([5_000, 10_000, 20_000, 50_000], id: \.self) { preset in
                        Button("₹\(preset / 1_000)k") {
                            budgetRupeesText = "\(preset)"
                        }
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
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
    @State private var note: String = ""
    @State private var date: Date = Date()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    TextField("Expense name (e.g. Groceries)", text: $title)
                        .padding(14)
                        .background(SemanticColors.surfaceMuted)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    TextField("Amount in ₹ (e.g. 450)", text: $amountText)
                        #if os(iOS)
                        .keyboardType(.decimalPad)
                        #endif
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .padding(14)
                        .background(SemanticColors.surfaceMuted)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    Text("Category")
                        .moneyverseTypography(.metadataLabel)
                        .foregroundStyle(SemanticColors.textSecondary)

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 112), spacing: 8)], spacing: 8) {
                        ForEach(PersonalExpenseCategory.allCases) { item in
                            let selected = category == item
                            Button {
                                category = item
                            } label: {
                                Label(item.rawValue, systemImage: item.systemImage)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(selected ? SemanticColors.onGold : SemanticColors.textPrimary)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 9)
                                    .frame(maxWidth: .infinity)
                                    .background(selected ? SemanticColors.accent : SemanticColors.surface)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(SemanticColors.border, lineWidth: 1))
                            }
                            .buttonStyle(PressFeedbackButtonStyle())
                        }
                    }

                    DatePicker("Date", selection: $date, displayedComponents: .date)
                        .tint(SemanticColors.accent)

                    TextField("Optional note", text: $note)
                        .padding(14)
                        .background(SemanticColors.surfaceMuted)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    PrimaryButton("Add Expense", systemImage: "plus", style: .goldOnDark, isEnabled: canSubmit) {
                        if let amount = parsedMoney {
                            onAdd(PersonalExpenseEntry(
                                title: title,
                                category: category,
                                amount: amount,
                                date: date,
                                note: note
                            ))
                            dismiss()
                        }
                    }
                    .padding(.top, 8)
                }
                .padding(24)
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

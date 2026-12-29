import Foundation

public enum PersonalExpenseCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case food = "Food"
    case housing = "Housing"
    case transport = "Transport"
    case utilities = "Utilities"
    case shopping = "Shopping"
    case health = "Health"
    case entertainment = "Entertainment"
    case other = "Other"

    public var id: String { rawValue }

    public var group: String {
        switch self {
        case .housing, .utilities, .health: return "Essentials"
        case .food, .transport: return "Daily Life"
        case .shopping, .entertainment, .other: return "Fun"
        }
    }

    public var systemImage: String {
        switch self {
        case .food: return "fork.knife"
        case .housing: return "house.fill"
        case .transport: return "tram.fill"
        case .utilities: return "bolt.fill"
        case .shopping: return "bag.fill"
        case .health: return "heart.fill"
        case .entertainment: return "sparkles.tv.fill"
        case .other: return "tag.fill"
        }
    }
}

public struct PersonalExpenseEntry: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var title: String
    public var category: PersonalExpenseCategory
    public var amount: Money
    public var date: Date
    public var paymentMethod: String
    public var note: String

    public init(
        id: UUID = UUID(),
        title: String,
        category: PersonalExpenseCategory,
        amount: Money,
        date: Date = Date(),
        paymentMethod: String = "UPI",
        note: String = ""
    ) {
        self.id = id
        self.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        self.category = category
        self.amount = amount
        self.date = date
        self.paymentMethod = paymentMethod
        self.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public static let paymentMethods = ["Cash", "UPI", "Card", "Savings"]
}

public struct PersonalCategoryTotal: Identifiable, Equatable, Sendable {
    public let category: PersonalExpenseCategory
    public let total: Money
    public var id: PersonalExpenseCategory { category }
}

/// Device-local budget & custom expense log saved in exact integer paise (`Money`).
public struct PersonalBudgetSnapshot: Codable, Equatable, Sendable {
    public var monthlyBudget: Money
    public var expenses: [PersonalExpenseEntry]
    public var updatedAt: Date

    public init(
        monthlyBudget: Money = Money(rupees: 10_000),
        expenses: [PersonalExpenseEntry] = [],
        updatedAt: Date = Date()
    ) {
        self.monthlyBudget = monthlyBudget
        self.expenses = expenses
        self.updatedAt = updatedAt
    }

    public var totalSpent: Money {
        expenses.reduce(.zeroINR) { $0 + $1.amount }
    }

    public var remaining: Money {
        monthlyBudget - totalSpent
    }

    public var isOverBudget: Bool {
        remaining.isNegative
    }

    public var spentFraction: Double {
        guard monthlyBudget.isPositive else { return totalSpent.isPositive ? 1.0 : 0.0 }
        return min(1.0, max(0.0, Double(totalSpent.minorUnits) / Double(monthlyBudget.minorUnits)))
    }

    public var totalsByCategory: [PersonalCategoryTotal] {
        var map: [PersonalExpenseCategory: Money] = [:]
        for entry in expenses {
            map[entry.category] = (map[entry.category] ?? .zeroINR) + entry.amount
        }
        return PersonalExpenseCategory.allCases.compactMap { category in
            guard let total = map[category], total.isPositive else { return nil }
            return PersonalCategoryTotal(category: category, total: total)
        }
        .sorted { $0.total > $1.total }
    }
}

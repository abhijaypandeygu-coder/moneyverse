import Foundation

public enum BudgetCategory: String, Codable, Equatable, CaseIterable, Identifiable, Sendable {
    case food
    case housing
    case transport
    case utilities
    case emergencyReserve
    case discretionary

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .food: return "Food & Groceries"
        case .housing: return "Housing & Rent"
        case .transport: return "Transport & Commute"
        case .utilities: return "Utilities & Essentials"
        case .emergencyReserve: return "Emergency Reserve"
        case .discretionary: return "Discretionary"
        }
    }

    public var description: String {
        switch self {
        case .food: return "Groceries and daily nutrition for the month."
        case .housing: return "Rent and fixed accommodation commitments."
        case .transport: return "Daily commuting and essential travel."
        case .utilities: return "Electricity, internet, and household basics."
        case .emergencyReserve: return "Dedicated buffer transferred to savings for surprises."
        case .discretionary: return "Non-essential wants, dining out, and entertainment."
        }
    }

    public var systemImage: String {
        switch self {
        case .food: return "cart.fill"
        case .housing: return "house.fill"
        case .transport: return "tram.fill"
        case .utilities: return "bolt.fill"
        case .emergencyReserve: return "shield.fill"
        case .discretionary: return "sparkles"
        }
    }

    public var isEssential: Bool {
        switch self {
        case .food, .housing, .transport, .utilities, .emergencyReserve:
            return true
        case .discretionary:
            return false
        }
    }

    public var recommendedAmount: Money {
        switch self {
        case .food: return Money(rupees: 2_500)
        case .housing: return Money(rupees: 3_500)
        case .transport: return Money(rupees: 1_000)
        case .utilities: return Money(rupees: 1_000)
        case .emergencyReserve: return Money(rupees: 1_500)
        case .discretionary: return Money(rupees: 500)
        }
    }

    public var minimumRequirement: Money {
        switch self {
        case .housing: return Money(rupees: 3_000)
        case .food: return Money(rupees: 1_500)
        default: return .zeroINR
        }
    }
}

public enum BudgetAllocationStatus: String, Codable, Equatable, Sendable {
    case unallocated = "Unallocated"
    case belowMinimum = "Below Minimum"
    case balanced = "Planned"
}

public struct BudgetAllocation: Identifiable, Codable, Equatable, Sendable {
    public let category: BudgetCategory
    public var allocatedAmount: Money

    public var id: BudgetCategory { category }

    public init(category: BudgetCategory, allocatedAmount: Money = .zeroINR) {
        self.category = category
        self.allocatedAmount = allocatedAmount
    }

    public var status: BudgetAllocationStatus {
        if allocatedAmount.isZero {
            return .unallocated
        }
        if allocatedAmount < category.minimumRequirement {
            return .belowMinimum
        }
        return .balanced
    }
}

public enum BudgetValidationError: LocalizedError, Equatable, Sendable {
    case negativeAllocation(BudgetCategory)
    case exceedsAvailableBudget(attempted: Money, available: Money)
    case noAvailableBudget

    public var errorDescription: String? {
        switch self {
        case .negativeAllocation(let category):
            return "Allocation for \(category.title) cannot be negative."
        case .exceedsAvailableBudget(let attempted, let available):
            return "Total allocation (\(attempted.formatted())) exceeds your available budget (\(available.formatted()))."
        case .noAvailableBudget:
            return "No available budget remains to allocate."
        }
    }
}

/// Planning model distributing available cash across categories without mutating `FinancialState`.
public struct BudgetPlan: Codable, Equatable, Sendable {
    public let totalBudget: Money
    public var allocations: [BudgetAllocation]
    public var isCommitted: Bool

    public init(
        totalBudget: Money,
        allocations: [BudgetAllocation]? = nil,
        isCommitted: Bool = false
    ) {
        self.totalBudget = totalBudget
        self.allocations = allocations ?? BudgetCategory.allCases.map {
            BudgetAllocation(category: $0, allocatedAmount: $0.recommendedAmount)
        }
        self.isCommitted = isCommitted
    }

    public var totalAllocated: Money {
        allocations.reduce(.zeroINR) { $0 + $1.allocatedAmount }
    }

    public var remainingUnallocated: Money {
        totalBudget - totalAllocated
    }

    public var utilizationRatio: Double {
        guard totalBudget.minorUnits > 0 else { return 0 }
        return min(max(0.0, Double(totalAllocated.minorUnits) / Double(totalBudget.minorUnits)), 1.0)
    }

    public func amount(for category: BudgetCategory) -> Money {
        allocations.first(where: { $0.category == category })?.allocatedAmount ?? .zeroINR
    }
}

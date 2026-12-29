import XCTest
@testable import moneyverse

final class PersonalBudgetTests: XCTestCase {
    func testBudgetCalculationsAndOverBudgetFlag() {
        var snapshot = PersonalBudgetSnapshot(monthlyBudget: Money(rupees: 5_000))
        snapshot.expenses = [
            PersonalExpenseEntry(title: "Groceries", category: .food, amount: Money(minorUnits: 250_050)),
            PersonalExpenseEntry(title: "Metro", category: .transport, amount: Money(minorUnits: 50_000))
        ]
        XCTAssertEqual(snapshot.totalSpent.minorUnits, 300_050)
        XCTAssertEqual(snapshot.remaining.minorUnits, 199_950)
        XCTAssertFalse(snapshot.isOverBudget)
        XCTAssertEqual(snapshot.totalsByCategory.first?.category, .food)

        snapshot.expenses.append(
            PersonalExpenseEntry(title: "Laptop Repair", category: .other, amount: Money(rupees: 3_000))
        )
        XCTAssertTrue(snapshot.isOverBudget)
        XCTAssertEqual(snapshot.remaining.minorUnits, -100_050)
    }

    @MainActor
    func testLocalPersistenceSavesAndClears() {
        let suite = "com.moneyverse.budget.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }

        let storage = PersonalBudgetStorage(userDefaults: defaults)
        var snapshot = PersonalBudgetSnapshot(monthlyBudget: Money(rupees: 20_000))
        snapshot.expenses.append(PersonalExpenseEntry(title: "Rent", category: .housing, amount: Money(rupees: 8_000)))
        storage.save(snapshot)

        let loaded = storage.load()
        XCTAssertEqual(loaded.monthlyBudget, Money(rupees: 20_000))
        XCTAssertEqual(loaded.expenses.count, 1)
        XCTAssertEqual(loaded.remaining, Money(rupees: 12_000))

        storage.clear()
        XCTAssertTrue(storage.load().expenses.isEmpty)
    }
}

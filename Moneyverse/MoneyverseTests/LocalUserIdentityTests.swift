import XCTest
@testable import moneyverse

final class LocalUserIdentityTests: XCTestCase {
    @MainActor
    func testDeviceLocalIsolationAndPersistence() {
        let suiteA = "com.moneyverse.deviceA.\(UUID().uuidString)"
        let suiteB = "com.moneyverse.deviceB.\(UUID().uuidString)"
        let defaultsA = UserDefaults(suiteName: suiteA)!
        let defaultsB = UserDefaults(suiteName: suiteB)!
        defer {
            defaultsA.removePersistentDomain(forName: suiteA)
            defaultsB.removePersistentDomain(forName: suiteB)
        }

        let deviceAStorage = LocalUserIdentityStorage(userDefaults: defaultsA)
        let deviceBStorage = LocalUserIdentityStorage(userDefaults: defaultsB)

        let person1 = LocalUserIdentity(
            displayName: "Aarav",
            jobRole: "Student",
            ageGroup: "18–24",
            primaryGoal: "Build Emergency Fund"
        )
        let person2 = LocalUserIdentity(
            displayName: "Ananya",
            jobRole: "Designer",
            ageGroup: "25–34",
            primaryGoal: "Grow My Savings"
        )

        deviceAStorage.save(person1)
        deviceBStorage.save(person2)

        XCTAssertEqual(deviceAStorage.load()?.displayName, "Aarav")
        XCTAssertEqual(deviceAStorage.load()?.jobRole, "Student")
        XCTAssertEqual(deviceBStorage.load()?.displayName, "Ananya")
        XCTAssertEqual(deviceBStorage.load()?.jobRole, "Designer")
        XCTAssertNotEqual(deviceAStorage.load()?.id, deviceBStorage.load()?.id)

        deviceAStorage.clear()
        XCTAssertNil(deviceAStorage.load())
        // Device B remains untouched
        XCTAssertEqual(deviceBStorage.load()?.displayName, "Ananya")
    }
}

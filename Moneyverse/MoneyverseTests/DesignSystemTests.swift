import SwiftUI
import XCTest
@testable import moneyverse

@MainActor
final class DesignSystemTests: XCTestCase {
    private var suiteName: String!
    private var userDefaults: UserDefaults!
    private var storageManager: AppStorageManager!

    override func setUp() {
        super.setUp()
        suiteName = "com.moneyverse.tests.designsystem.\(UUID().uuidString)"
        userDefaults = UserDefaults(suiteName: suiteName)
        userDefaults.removePersistentDomain(forName: suiteName)
        storageManager = AppStorageManager(userDefaults: userDefaults)
    }

    override func tearDown() {
        userDefaults.removePersistentDomain(forName: suiteName)
        storageManager = nil
        userDefaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testAppearanceManagerDefaultsToSystemAndPersistsSelection() {
        let manager = AppearanceManager(storage: storageManager)
        XCTAssertEqual(manager.themeMode, .system)
        XCTAssertNil(manager.preferredColorScheme)

        manager.setThemeMode(.dark)
        XCTAssertEqual(manager.preferredColorScheme, .dark)

        let relaunchedStorage = AppStorageManager(userDefaults: userDefaults)
        let relaunchedManager = AppearanceManager(storage: relaunchedStorage)
        XCTAssertEqual(relaunchedManager.themeMode, .dark)
        XCTAssertEqual(relaunchedManager.preferredColorScheme, .dark)
    }

    func testHexColorHandlesValidAndMalformedStringsSafely() {
        let navy = Color(hex: "#101C30")
        let navyNoHash = Color(hex: "101C30")
        let malformed = Color(hex: "INVALID")

        XCTAssertEqual(navy, navyNoHash)
        XCTAssertEqual(malformed, .clear)
    }

    func testMotionManagerRespectsReduceMotion() {
        XCTAssertNotNil(MotionManager.animation(AnimationPresets.editorialEaseOut, reduceMotion: false))
        XCTAssertNil(MotionManager.animation(AnimationPresets.editorialEaseOut, reduceMotion: true))
    }

    func testDesignSystemPreviewRouteIsPushableButNotWorldRoute() {
        XCTAssertTrue(AppRoute.designSystemPreview.isPushable)
        XCTAssertFalse(AppRoute.designSystemPreview.isWorldRoute)
        XCTAssertNil(AppRoute.designSystemPreview.simulationStage)
    }
}

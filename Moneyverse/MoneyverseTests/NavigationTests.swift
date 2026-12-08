import XCTest
@testable import Moneyverse

@MainActor
final class NavigationTests: XCTestCase {
    func testPushValidWorldRoute() {
        let manager = NavigationManager()

        let didPush = manager.push(.worldSurvive)

        XCTAssertTrue(didPush)
        XCTAssertEqual(manager.routes, [.worldSurvive])
        XCTAssertEqual(manager.currentRoute, .worldSurvive)
        XCTAssertTrue(manager.canGoBack)
    }

    func testRejectInvalidRootRoutesAndDuplicateConsecutiveRoute() {
        let manager = NavigationManager()

        XCTAssertFalse(manager.push(.welcome))
        XCTAssertFalse(manager.push(.onboarding))
        XCTAssertFalse(manager.push(.dashboard))
        XCTAssertTrue(manager.routes.isEmpty)

        XCTAssertTrue(manager.push(.worldDetect))
        XCTAssertFalse(manager.push(.worldDetect))
        XCTAssertEqual(manager.routes, [.worldDetect])
    }

    func testPopRoute() {
        let manager = NavigationManager()
        manager.push(.worldSurvive)
        manager.push(.worldGrow)

        let popped = manager.pop()

        XCTAssertEqual(popped, .worldGrow)
        XCTAssertEqual(manager.routes, [.worldSurvive])
    }

    func testReturnToDashboardClearsStack() {
        let manager = NavigationManager()
        manager.push(.worldSurvive)
        manager.push(.worldRipple)

        manager.returnToDashboard()

        XCTAssertTrue(manager.routes.isEmpty)
        XCTAssertNil(manager.currentRoute)
        XCTAssertFalse(manager.canGoBack)
    }

    func testResetNavigationPath() {
        let manager = NavigationManager()
        manager.push(.worldDetect)
        manager.push(.worldGrow)

        manager.reset()

        XCTAssertTrue(manager.routes.isEmpty)
    }
}

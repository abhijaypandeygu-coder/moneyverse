import XCTest
@testable import moneyverse

final class AppLanguageTests: XCTestCase {
    func testContainsAll22EighthScheduleLanguagesPlusEnglish() {
        let eighthSchedule = AppLanguage.allCases.filter(\.isEighthSchedule)
        XCTAssertEqual(eighthSchedule.count, 22)
        XCTAssertEqual(AppLanguage.allCases.count, 23)
        XCTAssertTrue(AppLanguage.urdu.isRTL)
        XCTAssertTrue(AppLanguage.sindhi.isRTL)
        XCTAssertFalse(AppLanguage.hindi.isRTL)
        XCTAssertEqual(AppLanguage.tamil.speechLocale, "ta-IN")
        XCTAssertEqual(AppLanguage.hindi.speechLocale, "hi-IN")
    }

    @MainActor
    func testLanguagePersistsLocally() {
        let suite = "com.moneyverse.lang.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }

        let manager = LanguageManager(userDefaults: defaults)
        XCTAssertEqual(manager.selectedLanguage, .english)

        manager.selectedLanguage = .hindi
        let reloaded = LanguageManager(userDefaults: defaults)
        XCTAssertEqual(reloaded.selectedLanguage, .hindi)
        XCTAssertEqual(reloaded.copy.continueButton, "आगे बढ़ें")
    }
}

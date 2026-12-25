import XCTest

final class ConverterTests: AppTestCase {
    func testConvertsWithLiveRates() throws {
        waitFor(app.text("US Dollar"), timeout: 30)
        XCTAssertTrue(app.text("Turkish Lira").exists)
        sleep(1)
        try screenshot("euro")

        app.buttons.matching(NSPredicate(format: "identifier == 'currency' OR label CONTAINS 'EUR'")).firstMatch.tap()
        let dollar = app.buttons["USD"]
        waitFor(dollar)
        dollar.tap()
        // The list has the euro now, because the amount is in dollars.
        waitFor(app.text("Euro"), timeout: 30)
        sleep(1)
        try screenshot("dollar")
    }
}

import XCTest

final class ScreenTests: XCTestCase {
    func testPlayingScreen() {
        let app = XCUIApplication()
        app.launch()
        app.buttons["base3"].tap()
        app.buttons["di"].tap()
        XCTAssertTrue(app.buttons["di"].isSelected)
        XCTAssertTrue(app.buttons["base3"].isSelected)
        XCTAssertTrue(app.buttons["base-5"].isHittable)
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "playing"; shot.lifetime = .keepAlways
        add(shot)
        app.buttons["stop"].tap()
        XCTAssertFalse(app.buttons["di"].isSelected)
    }
}

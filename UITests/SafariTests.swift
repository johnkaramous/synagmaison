import XCTest

final class SafariTests: XCTestCase {
    let safari = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")
    let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    override func setUp() { continueAfterFailure = true }

    func say(_ what: String, _ app: XCUIApplication) -> String {
        let line = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'dbg v'")).firstMatch
        let text = line.waitForExistence(timeout: 15) ? line.label : "(no page)"
        print("RESULT \(what): \(text)")
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot()); shot.name = what; shot.lifetime = .keepAlways; add(shot)
        return text
    }
    func pressLock() { XCUIDevice.shared.perform(NSSelectorFromString("pressLockButton")) }
    func unlock() {
        pressLock(); sleep(2)
        springboard.coordinate(withNormalizedOffset: .init(dx: 0.5, dy: 0.98)).press(forDuration: 0.1, thenDragTo: springboard.coordinate(withNormalizedOffset: .init(dx: 0.5, dy: 0.2)))
        sleep(2)
    }
    func round(_ app: XCUIApplication, _ name: String) {
        let key = app.switches["ΔΙ"].firstMatch
        if !key.waitForExistence(timeout: 40) {
print("RESULT \(name) screen: " + app.debugDescription.split(separator: "\n").filter { $0.contains("label:") || $0.contains("Button") || $0.contains("StaticText") }.prefix(90).map { "RESULT " + $0.trimmingCharacters(in: .whitespaces) }.joined(separator: "\n"))
            XCTFail("page not shown"); return
        }
        key.tap(); sleep(6)
        XCTAssertTrue(say("\(name) playing", app).contains("paused=false"))
        XCUIDevice.shared.press(.home); sleep(25); app.activate(); sleep(4)
        XCTAssertTrue(say("\(name) after home 25s", app).contains("paused=false"))
        pressLock(); sleep(45); unlock(); app.activate(); sleep(4)
        XCTAssertTrue(say("\(name) after lock 45s", app).contains("paused=false"))
        app.switches["ΠΑ"].firstMatch.tap(); sleep(4)
        XCTAssertTrue(say("\(name) other note", app).contains("note=pa"))
        app.buttons["STOP"].firstMatch.tap(); sleep(1)
        pressLock(); sleep(20); unlock(); app.activate(); sleep(4)
        app.switches["ΓΑ"].firstMatch.tap(); sleep(4)
        XCTAssertTrue(say("\(name) stopped, locked, new note", app).contains("note=ga"))
    }
    func testASafari() {
        if safari.state != .runningForeground { safari.activate() }; sleep(3)
        if !safari.switches["ΔΙ"].firstMatch.waitForExistence(timeout: 60) { XCUIDevice.shared.system.open(URL(string: "http://127.0.0.1:8000/?debug")!) }
        round(safari, "Safari")
    }
    func testBHomeScreen() throws {
        if safari.state != .runningForeground { safari.activate() }; sleep(3)
        if !safari.switches["ΔΙ"].firstMatch.waitForExistence(timeout: 20) { XCUIDevice.shared.system.open(URL(string: "http://127.0.0.1:8000/?debug")!) }
        _ = safari.switches["ΔΙ"].firstMatch.waitForExistence(timeout: 40)
        print("RESULT toolbar:\n" + safari.debugDescription.split(separator: "\n").filter { $0.contains("Button") }.prefix(40).map { "RESULT " + $0.trimmingCharacters(in: .whitespaces) }.joined(separator: "\n"))
        for name in ["Share", "ShareButton", "MoreMenuButton", "More"] where safari.buttons[name].firstMatch.exists { safari.buttons[name].firstMatch.tap(); sleep(2); if name.hasPrefix("Share") { break } }
        if safari.buttons["Share"].firstMatch.exists { safari.buttons["Share"].firstMatch.tap(); sleep(6) }
        func hit(_ label: String) -> Bool {
            for _ in 0..<5 {
                let e = safari.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH[c] %@", label)).firstMatch
                if e.exists && e.isHittable { e.tap(); return true }
                safari.swipeUp(); sleep(1)
            }
            return false
        }
        if !hit("Add to Home Screen") { _ = hit("View More"); sleep(2); if !hit("Add to Home Screen") { print("RESULT menu:\n" + safari.debugDescription.split(separator: "\n").filter { $0.contains("label:") }.prefix(120).map { "RESULT " + $0.trimmingCharacters(in: .whitespaces) }.joined(separator: "\n")); throw XCTSkip("no menu") } }
        sleep(3)
        let add = safari.buttons["Add"].firstMatch
        let field = safari.textFields.firstMatch
        if field.exists { print("RESULT title field: \(field.value ?? "")") }
        guard add.waitForExistence(timeout: 8) else { print("RESULT no Add button\n" + safari.debugDescription.prefix(5000)); throw XCTSkip("no add") }
        add.tap(); sleep(4)
        XCUIDevice.shared.press(.home); sleep(2)
        let icon = springboard.icons.matching(NSPredicate(format: "label CONTAINS[c] 'SYNAGMA'")).firstMatch
        for _ in 0..<3 where !icon.isHittable { springboard.swipeLeft(); sleep(1) }
        icon.tap(); sleep(5)
        let web = XCUIApplication(bundleIdentifier: "com.apple.webapp")
        let app = web.state == .runningForeground ? web : springboard
        print("RESULT home screen app state: \(web.state.rawValue)")
        round(app, "Icon")
    }
}

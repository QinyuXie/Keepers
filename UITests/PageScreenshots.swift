import XCTest

final class PageScreenshots: XCTestCase {
    func testPages() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        func launch(_ page: String) {
            app.launchArguments = [
                "-" + page, "-AppleLanguages", "(zh-Hans)", "-AppleLocale", "zh_CN",
                "-referenceDate", "2026-12-01T17:00:00Z", "-timeZone", "UTC"
            ]
            app.launch()
            XCTAssertTrue(app.wait(for: .runningForeground, timeout: 30))
        }
        func capture(_ page: String, when control: XCUIElement) {
            let ready = NSPredicate(format: "exists == true AND hittable == true")
            let expectation = XCTNSPredicateExpectation(predicate: ready, object: control)
            XCTAssertEqual(XCTWaiter.wait(for: [expectation], timeout: 30), .completed)
            let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
            attachment.name = page
            attachment.lifetime = .keepAlways
            add(attachment)
        }
        launch("home")
        XCTAssertTrue(app.buttons["moment-tokyo"].waitForExistence(timeout: 30))
        capture("home", when: app.searchFields.firstMatch)
        app.buttons["moment-workout-sunset"].tap()
        XCTAssertTrue(app.staticTexts["第 1 / 2 组 · 共 8 张"].waitForExistence(timeout: 10))
        app.buttons["照片 2"].tap()
        app.buttons["选中"].tap()
        XCTAssertTrue(app.staticTexts["本组已选 2 张"].exists)
        app.buttons["下一组 ›"].tap()
        XCTAssertTrue(app.staticTexts["第 2 / 2 组 · 共 28 张"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["查看结果 ›"].exists)
        XCTAssertTrue(app.staticTexts["本组已选 1 张"].exists)
        app.buttons["查看结果 ›"].tap()
        XCTAssertTrue(app.staticTexts["已挑出 3 张"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["剩下的 33 张"].exists)
        app.buttons["查看 ›"].tap()
        XCTAssertTrue(app.navigationBars["剩下的 33 张"].waitForExistence(timeout: 10))
        app.navigationBars.buttons["完成"].tap()
        app.buttons["完成"].tap()
        app.buttons["moment-lunch"].tap()
        app.buttons["查看结果 ›"].tap()
        XCTAssertTrue(app.staticTexts["昨天 · 午饭"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["剩下的 10 张"].exists)
        launch("picking")
        capture("picking", when: app.buttons["下一组 ›"])
        app.buttons["照片 2"].tap()
        XCTAssertTrue(app.staticTexts["轻微模糊"].firstMatch.exists)
        launch("result")
        capture("result", when: app.buttons["完成"])
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.buttons["下一组 ›"].waitForExistence(timeout: 10))
    }
}

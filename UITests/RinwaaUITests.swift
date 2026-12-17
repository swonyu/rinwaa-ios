import XCTest

final class RinwaaUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["--uitest-english"]
        app.launch()
    }

    override func tearDownWithError() throws {
        if testRun?.hasSucceeded == false {
            let tree = XCTAttachment(string: app.debugDescription)
            tree.name = "Failed-test-accessibility-hierarchy"
            tree.lifetime = .keepAlways
            add(tree)
            let capture = XCTAttachment(screenshot: app.screenshot())
            capture.name = "Failed-test-screen"
            capture.lifetime = .keepAlways
            add(capture)
        }
        app = nil
    }

    private func find(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    private func reveal(_ element: XCUIElement) {
        for _ in 0..<8 {
            if element.exists && element.isHittable { return }
            app.swipeUp()
        }
    }

    private func enter(_ input: String) {
        let field = app.textFields["numberInput"]
        reveal(field)
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText(input)
        let done = app.buttons["Done"]
        if done.exists { done.tap() }
        let search = app.buttons["searchButton"]
        reveal(search)
        search.tap()
    }

    func testNationalSearchIsTruthfulAndEditsInvalidateIt() throws {
        enter("0501234567")
        let empty = find("noIdentity")
        reveal(empty)
        XCTAssertTrue(empty.waitForExistence(timeout: 5))
        XCTAssertTrue(find("formattedNumber").exists)
        XCTAssertEqual(find("formattedNumber").label, "0 5 0 1 2 3 4 5 6 7")
        XCTAssertTrue(find("copyNumber").exists)
        for _ in 0..<4 { app.swipeDown() }
        let field = app.textFields["numberInput"]
        reveal(field)
        field.tap()
        field.typeText("8")
        XCTAssertFalse(find("noIdentity").exists)
    }

    func testArabicDigitsAreNormalized() throws {
        enter("٠٥٠١٢٣٤٥٦٧")
        reveal(find("formattedNumber"))
        XCTAssertTrue(find("formattedNumber").exists)
        XCTAssertEqual(find("formattedNumber").label, "0 5 0 1 2 3 4 5 6 7")
        XCTAssertTrue(find("noIdentity").exists)
    }

    func testForeignNumberDoesNotBecomeSaudi() throws {
        enter("+14155552671")
        reveal(find("inputError"))
        XCTAssertTrue(find("inputError").exists)
        XCTAssertFalse(find("copyNumber").exists)
    }

    func testShortCodeHasNoInternationalCopy() throws {
        enter("112")
        reveal(find("shortCodeNotice"))
        XCTAssertTrue(find("shortCodeNotice").exists)
        XCTAssertFalse(find("copyNumber").exists)
    }

    func testDemoIsSeparateMaskedAndNotDialable() throws {
        let button = app.buttons["showDemo"]
        reveal(button)
        button.tap()
        XCTAssertTrue(find("demoBadge").waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["05X XXX XXXX"].exists)
        XCTAssertFalse(find("copyNumber").exists)
        XCTAssertFalse(app.buttons["Call"].exists)
        app.buttons["closeDemo"].tap()
        XCTAssertFalse(find("noIdentity").exists)
    }

    func testContactExplanationCanBeDeclined() throws {
        let button = app.buttons["chooseContact"]
        reveal(button)
        button.tap()
        XCTAssertTrue(app.buttons["confirmContactPicker"].waitForExistence(timeout: 5))
        let cancel = app.buttons["cancelContactPicker"]
        reveal(cancel)
        cancel.tap()
        XCTAssertTrue(app.textFields["numberInput"].exists)
        XCTAssertFalse(app.alerts.firstMatch.exists)
    }

    func testCallerIDReportsSimulatorLimitation() throws {
        app.tabBars.buttons["Caller ID"].tap()
        XCTAssertTrue(find("callerStatus").waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Verification requires an iPhone"].exists)
        XCTAssertFalse(app.buttons["openCallerSettings"].exists)
    }

    func testRightsExplainsNoPublicRecords() throws {
        app.tabBars.buttons["Privacy"].tap()
        let rights = app.buttons["rightsLink"]
        reveal(rights)
        rights.tap()
        XCTAssertTrue(find("rightsEmptyState").waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Submit"].exists)
    }

    func testArabicLayoutLanguageAndScreenshot() throws {
        app.terminate()
        app.launchArguments = ["--uitest-arabic"]
        app.launch()
        XCTAssertTrue(app.tabBars.buttons["البحث"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["languageToggle"].exists)
        let capture = XCTAttachment(screenshot: app.screenshot())
        capture.name = "Rinwaa-Arabic-Search"
        capture.lifetime = .keepAlways
        add(capture)
        app.buttons["languageToggle"].tap()
        XCTAssertTrue(app.tabBars.buttons["Search"].waitForExistence(timeout: 5))
    }

    func testSearchAccessibilityAudit() throws {
        try app.performAccessibilityAudit()
    }

    func testCallerAccessibilityAudit() throws {
        app.tabBars.buttons["Caller ID"].tap()
        XCTAssertTrue(find("callerStatus").waitForExistence(timeout: 5))
        try app.performAccessibilityAudit()
    }

    func testPopulatedResultAccessibilityAudit() throws {
        enter("0501234567")
        reveal(find("copyNumber"))
        XCTAssertTrue(find("noIdentity").exists)
        try app.performAccessibilityAudit()
    }

    func testBackgroundingDiscardsTheNumber() throws {
        enter("0501234567")
        reveal(find("noIdentity"))
        XCTAssertTrue(find("noIdentity").exists)
        XCUIDevice.shared.press(.home)
        app.activate()
        XCTAssertFalse(find("noIdentity").exists)
        XCTAssertFalse(app.buttons["clearNumber"].exists)
    }

    func testMockAdIsOptionalAndDismissible() throws {
        app.tabBars.buttons["Privacy"].tap()
        let toggle = app.switches["adPreviewToggle"]
        reveal(toggle)
        XCTAssertFalse(find("mockAdLabel").exists)
        toggle.tap()
        reveal(find("mockAdLabel"))
        XCTAssertTrue(find("mockAdLabel").exists)
        let close = app.buttons["dismissAd"]
        reveal(close)
        close.tap()
        XCTAssertFalse(find("mockAdLabel").exists)
        app.tabBars.buttons["Search"].tap()
        XCTAssertTrue(app.textFields["numberInput"].exists)
    }

    func testLargeTextCoreActionsRemainReachable() throws {
        app.terminate()
        app.launchArguments = ["--uitest-arabic", "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        let search = app.buttons["searchButton"]
        reveal(search)
        XCTAssertTrue(search.isHittable)
        let contacts = app.buttons["chooseContact"]
        reveal(contacts)
        XCTAssertTrue(contacts.isHittable)
        let capture = XCTAttachment(screenshot: app.screenshot())
        capture.name = "Rinwaa-Arabic-Largest-Text"
        capture.lifetime = .keepAlways
        add(capture)
    }
}

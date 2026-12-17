import XCTest

final class MovieQuizUITests: XCTestCase {

    var app: XCUIApplication!


    override func setUpWithError() throws {
        try super.setUpWithError()

        app = XCUIApplication()
        app.launchArguments = ["UITesting"]
        app.launch()

        continueAfterFailure = false

    }

    override func tearDownWithError() throws {
        try super.tearDownWithError()

        app.terminate()
        app = nil
    }

    func testYesButton() {
        waitForQuestion(number: 1)

        let firstPoster = app.images["Poster"]
        let firstPosterData = firstPoster.screenshot().pngRepresentation

        app.buttons["Yes"].tap()
        waitForQuestion(number: 2)

        let secondPoster = app.images["Poster"]
        let secondPosterData = secondPoster.screenshot().pngRepresentation

        let indexLabel = app.staticTexts["Index"]

        XCTAssertNotEqual(firstPosterData, secondPosterData)
        XCTAssertEqual(indexLabel.label, "2/10")
    }

    func testNoButton() {
        waitForQuestion(number: 1)

        let firstPoster = app.images["Poster"]
        let firstPosterData = firstPoster.screenshot().pngRepresentation

        app.buttons["No"].tap()
        waitForQuestion(number: 2)

        let secondPoster = app.images["Poster"]
        let secondPosterData = secondPoster.screenshot().pngRepresentation

        let indexLabel = app.staticTexts["Index"]

        XCTAssertNotEqual(firstPosterData, secondPosterData)
        XCTAssertEqual(indexLabel.label, "2/10")
    }

    func testGameFinish() {
        for number in 1...10 {
            waitForQuestion(number: number)
            app.buttons["No"].tap()
        }

        let alert = app.alerts["Game results"]

        XCTAssertTrue(alert.waitForExistence(timeout: 10))
        XCTAssertEqual(alert.label, "Этот раунд окончен!")
        XCTAssertEqual(alert.buttons.firstMatch.label, "Сыграть ещё раз")
    }

    func testAlertDismiss() {
        for number in 1...10 {
            waitForQuestion(number: number)
            app.buttons["No"].tap()
        }

        let alert = app.alerts["Game results"]

        XCTAssertTrue(alert.waitForExistence(timeout: 10))

        alert.buttons.firstMatch.tap()

        waitForQuestion(number: 1)

        let indexLabel = app.staticTexts["Index"]

        XCTAssertFalse(alert.exists)
        XCTAssertEqual(indexLabel.label, "1/10")
    }

    // MARK: - Private Methods

    private func waitForQuestion(number: Int) {
        let indexLabel = app.staticTexts["Index"]
        let noButton = app.buttons["No"]
        let yesButton = app.buttons["Yes"]


        let predicate = NSPredicate { _, _ in
            indexLabel.exists &&
            indexLabel.label == "\(number)/10" &&
            noButton.exists &&
            noButton.isEnabled &&
            yesButton.exists &&
            yesButton.isEnabled
        }

        let expectation = XCTNSPredicateExpectation(
            predicate: predicate,
            object: nil
        )

        wait(for: [expectation], timeout: 10)
    }
}

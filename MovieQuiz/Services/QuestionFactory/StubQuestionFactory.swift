import UIKit

final class StubQuestionFactory: QuestionFactoryProtocol {

    // MARK: - Private Properties

    private weak var delegate: QuestionFactoryDelegate?
    private var currentIndex = 0
    private let questions: [QuizQuestion]

    // MARK: - Initialization

    init(delegate: QuestionFactoryDelegate?) {
        self.delegate = delegate

        guard let firstImage = UIImage(named: "The Dark Knight")?.pngData(),
              let secondImage = UIImage(named: "Old")?.pngData() else {
            preconditionFailure("Unable to load test images")
        }

        questions = [
            QuizQuestion(
                image: firstImage,
                text: "Рейтинг этого фильма больше, чем 7?",
                correctAnswer: true
            ),
            QuizQuestion(
                image: secondImage,
                text: "Рейтинг этого фильма больше, чем 7?",
                correctAnswer: false
            )
        ]
    }

    // MARK: - QuestionFactoryProtocol

    func loadData() {
        currentIndex = 0
        delegate?.didLoadDataFromServer()
    }

    func requestNextQuestion() {
        let question = questions[currentIndex]

        currentIndex = (currentIndex + 1) % questions.count

        delegate?.didReceiveNextQuestion(question: question)
    }
}

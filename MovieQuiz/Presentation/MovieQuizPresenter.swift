import Foundation

final class MovieQuizPresenter: QuestionFactoryDelegate {

    // MARK: - Private Properties

    private let statisticService: StatisticServiceProtocol = StatisticService()
    private var questionFactory: QuestionFactoryProtocol?
    private weak var viewController: MovieQuizViewControllerProtocol?

    private var currentQuestion: QuizQuestion?
    private let questionsAmount: Int = 10
    private var currentQuestionIndex: Int = 0
    private var correctAnswers: Int = 0

    private let perfectResultText = "Поздравляем, вы ответили на %ld из %ld!"
    private let quizResultText = "Вы ответили на %ld из %ld, попробуйте ещё раз!"

    // MARK: - Initialization

    init(viewController: MovieQuizViewControllerProtocol) {
        self.viewController = viewController

        questionFactory = QuestionFactory(
            moviesLoader: MoviesLoader(),
            delegate: self
        )

        if ProcessInfo.processInfo.arguments.contains("UITesting") {
            questionFactory = StubQuestionFactory(delegate: self)
        }
    }

    // MARK: - QuestionFactoryDelegate

    func didLoadDataFromServer() {
        questionFactory?.requestNextQuestion()
    }

    func didFailToLoadData(with error: Error) {
        let message = error.localizedDescription
        viewController?.showNetworkError(message: message)
    }

    func didReceiveNextQuestion(question: QuizQuestion?) {
        guard let question else { return }

        currentQuestion = question

        let viewModel = convert(model: question)

        DispatchQueue.main.async { [weak self] in
            self?.viewController?.show(quiz: viewModel)
            self?.viewController?.hideLoadingIndicator()
        }
    }

    // MARK: - Public Methods

    func start() {
        viewController?.showLoadingIndicator()
        questionFactory?.loadData()
    }

    func yesButtonClicked() {
        didAnswer(isYes: true)
    }

    func noButtonClicked() {
        didAnswer(isYes: false)
    }

    func restartGame() {
        currentQuestionIndex = 0
        correctAnswers = 0

        questionFactory?.requestNextQuestion()
    }

    func retryLoading() {
        currentQuestionIndex = 0
        correctAnswers = 0
        currentQuestion = nil

        viewController?.showLoadingIndicator()
        questionFactory?.loadData()
    }

    func convert(model: QuizQuestion) -> QuizStepViewModel {
        QuizStepViewModel(
            image: model.image,
            question: model.text,
            questionNumber: "\(currentQuestionIndex + 1)/\(questionsAmount)"
        )
    }
    // MARK: - Private Methods

    private func isLastQuestion() -> Bool {
        currentQuestionIndex == questionsAmount - 1
    }

    private func switchToNextQuestion() {
        currentQuestionIndex += 1
    }

    private func didAnswer(isYes: Bool) {
        guard let currentQuestion = currentQuestion else {
            return
        }

        let givenAnswer = isYes

        proceedWithAnswer(
            isCorrect: givenAnswer == currentQuestion.correctAnswer
        )
    }

    private func didAnswer(isCorrectAnswer: Bool) {
        if isCorrectAnswer {
            correctAnswers += 1
        }
    }

    private func proceedWithAnswer(isCorrect: Bool) {
        didAnswer(isCorrectAnswer: isCorrect)

        viewController?.highlightImageBorder(
            isCorrectAnswer: isCorrect
        )

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }

            self.proceedToNextQuestionOrResults()
        }
    }

    private func proceedToNextQuestionOrResults() {
        if isLastQuestion() {
            let viewModel = QuizResultsViewModel(
                title: "Этот раунд окончен!",
                text: makeResultsMessage(),
                buttonText: "Сыграть ещё раз"
            )

            viewController?.show(quiz: viewModel)
        } else {
            switchToNextQuestion()
            questionFactory?.requestNextQuestion()
        }
    }

    private func makeResultsMessage() -> String {
        statisticService.store(
            correct: correctAnswers,
            total: questionsAmount
        )

        let bestGame = statisticService.bestGame

        let currentGameResultLine = correctAnswers == questionsAmount
        ? String(format: perfectResultText, questionsAmount, questionsAmount)
        : String(format: quizResultText, correctAnswers, questionsAmount)

        let totalPlaysCountLine = "Количество сыгранных квизов: \(statisticService.gamesCount)"

        let bestGameInfoLine = "Рекорд: \(bestGame.correct)/\(bestGame.total)"
        + " (\(bestGame.date.dateTimeString))"

        let averageAccuracyLine = "Средняя точность: \(String(format: "%.2f", statisticService.totalAccuracy))%"

        let resultMessage = [
            currentGameResultLine,
            totalPlaysCountLine,
            bestGameInfoLine,
            averageAccuracyLine
        ].joined(separator: "\n")

        return resultMessage
    }
}

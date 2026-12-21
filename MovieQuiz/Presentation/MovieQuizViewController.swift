import UIKit

final class MovieQuizViewController: UIViewController, MovieQuizViewControllerProtocol {

    // MARK: - Private Properties

    private var presenter: MovieQuizPresenter!
    private var alertPresenter = AlertPresenter()


    // MARK: - IBOutlets

    @IBOutlet private weak var quizContentStackView: UIStackView!
    @IBOutlet private weak var imageView: UIImageView!
    @IBOutlet private weak var counterLabel: UILabel!
    @IBOutlet private weak var textLabel: UILabel!
    @IBOutlet private weak var noButton: UIButton!
    @IBOutlet private weak var yesButton: UIButton!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        presenter = MovieQuizPresenter(viewController: self)
        imageView.layer.cornerRadius = 20

        presenter.start()

    }


    // MARK: - IBActions

    @IBAction private func yesButtonClicked(_ sender: UIButton) {
        presenter.yesButtonClicked()

    }

    @IBAction private func noButtonClicked(_ sender: UIButton) {
        presenter.noButtonClicked()

    }

    // MARK: - UI Updates

    func show(quiz step: QuizStepViewModel) {
        imageView.image = UIImage(data: step.image) ?? UIImage()
        textLabel.text = step.question
        counterLabel.text = step.questionNumber

        imageView.layer.borderWidth = 0

        yesButton.isEnabled = true
        noButton.isEnabled = true

        quizContentStackView.isHidden = false
    }

    func show(quiz result: QuizResultsViewModel) {
        let model = AlertModel(
            title: result.title,
            message: result.text,
            buttonText: result.buttonText
        ) { [weak self] in
            guard let self = self else { return }

            self.presenter.restartGame()
        }

        alertPresenter.show(in: self, model: model)
    }

    func highlightImageBorder(isCorrectAnswer: Bool) {
        yesButton.isEnabled = false
        noButton.isEnabled = false

        imageView.layer.masksToBounds = true
        imageView.layer.borderWidth = 8

        imageView.layer.borderColor = isCorrectAnswer
        ? UIColor.ypGreen.cgColor
        : UIColor.ypRed.cgColor
    }

    // MARK: - Loading State

    func showLoadingIndicator() {
        quizContentStackView.isHidden = true

        activityIndicator.isHidden = false
        activityIndicator.startAnimating()

        yesButton.isEnabled = false
        noButton.isEnabled = false
    }

    func hideLoadingIndicator() {
        activityIndicator.stopAnimating()
        activityIndicator.isHidden = true
    }

    // MARK: - Error State

    func showNetworkError(message: String) {
        hideLoadingIndicator()

        yesButton.isEnabled = false
        noButton.isEnabled = false

        let model = AlertModel(
            title: "Ошибка",
            message: message,
            buttonText: "Попробовать ещё раз"
        ) { [weak self] in
            guard let self = self else { return }

            self.presenter.retryLoading()
        }
        alertPresenter.show(in: self, model: model)

    }
}


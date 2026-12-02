import UIKit

final class LessonViewController: UIViewController {
    var lesson: Lesson!
    private var selectedAnswer: Int?

    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var summaryLabel: UILabel!
    @IBOutlet private weak var contentLabel: UILabel!
    @IBOutlet private weak var questionLabel: UILabel!
    @IBOutlet private var answerButtons: [UIButton]!
    @IBOutlet private weak var feedbackLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let lesson else { return }
        title = "Day \(lesson.id)"
        titleLabel.text = lesson.title
        summaryLabel.text = lesson.summary
        contentLabel.text = lesson.content
        contentLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        questionLabel.text = lesson.question

        for (index, button) in (answerButtons ?? []).sorted(by: { $0.tag < $1.tag }).enumerated() {
            button.setTitle(lesson.options.indices.contains(index) ? lesson.options[index] : "", for: .normal)
            button.titleLabel?.numberOfLines = 0
            button.contentHorizontalAlignment = .leading
            button.accessibilityHint = "Select this answer"
        }
    }

    @IBAction private func selectAnswer(_ sender: UIButton) {
        selectedAnswer = sender.tag
        for button in answerButtons.sorted(by: { $0.tag < $1.tag }) {
            let isSelected = button.tag == sender.tag
            button.backgroundColor = isSelected ? Style.mint : .secondarySystemGroupedBackground
            button.layer.borderWidth = isSelected ? 1 : 0
            button.layer.borderColor = Style.green.cgColor
        }
        feedbackLabel.text = "Answer selected. Tap Check answer when you’re ready."
        feedbackLabel.textColor = Style.muted
    }

    @IBAction private func checkAnswer(_ sender: UIButton) {
        guard let selectedAnswer else {
            feedbackLabel.text = "Please choose an answer first."
            feedbackLabel.textColor = .systemRed
            return
        }
        guard selectedAnswer == lesson.correctAnswer else {
            feedbackLabel.text = "Not quite—try another option. You can do it!"
            feedbackLabel.textColor = .systemRed
            return
        }

        let earned = ProgressStore.shared.complete(lesson)
        feedbackLabel.text = earned ? "Correct! Lesson complete — +25 points 🎉" : "Correct! You’ve already completed this lesson."
        feedbackLabel.textColor = Style.green
        answerButtons.forEach { $0.isEnabled = false }
    }
}

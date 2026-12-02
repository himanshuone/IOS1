import UIKit

final class DashboardViewController: UIViewController {
    private let lessons = CourseRepository.shared.loadLessons()
    private let progress = ProgressStore.shared

    @IBOutlet private weak var progressLabel: UILabel!
    @IBOutlet private weak var pointsLabel: UILabel!
    @IBOutlet private weak var streakLabel: UILabel!
    @IBOutlet private weak var progressBar: UIProgressView!
    @IBOutlet private weak var quoteLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Python in 30 Days"
        refreshProgress()
        LessonService.shared.fetchDailyQuote { [weak self] quote in
            guard let quote else { return }
            self?.quoteLabel.text = quote
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshProgress()
    }

    private func refreshProgress() {
        let completed = progress.completedIDs.count
        progressLabel.text = "Level \(progress.level)  ·  \(completed) of \(lessons.count) lessons completed"
        pointsLabel.text = "⭐  \(progress.points) points"
        streakLabel.text = "🔥  \(progress.streak) day streak"
        progressBar.setProgress(lessons.isEmpty ? 0 : Float(completed) / Float(lessons.count), animated: true)
    }
}

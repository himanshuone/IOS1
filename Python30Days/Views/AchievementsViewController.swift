import UIKit

final class AchievementsViewController: UIViewController {
    private let store = ProgressStore.shared

    @IBOutlet private weak var levelLabel: UILabel!
    @IBOutlet private weak var pointsLabel: UILabel!
    @IBOutlet private weak var streakLabel: UILabel!
    @IBOutlet private weak var completionLabel: UILabel!
    @IBOutlet private weak var firstBadgeLabel: UILabel!
    @IBOutlet private weak var weekBadgeLabel: UILabel!
    @IBOutlet private weak var halfwayBadgeLabel: UILabel!
    @IBOutlet private weak var completeBadgeLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Your achievements"
        refreshProgress()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshProgress()
    }

    private func refreshProgress() {
        let completed = store.completedIDs.count
        levelLabel.text = "Level \(store.level)"
        pointsLabel.text = "⭐  \(store.points) points"
        streakLabel.text = "🔥  \(store.streak)-day streak"
        completionLabel.text = "\(completed) of 30 lessons complete"
        firstBadgeLabel.text = badgeText("First Steps", requirement: 1, earned: completed >= 1)
        weekBadgeLabel.text = badgeText("Week One", requirement: 7, earned: completed >= 7)
        halfwayBadgeLabel.text = badgeText("Halfway Hero", requirement: 15, earned: completed >= 15)
        completeBadgeLabel.text = badgeText("Python Graduate", requirement: 30, earned: completed >= 30)
    }

    private func badgeText(_ name: String, requirement: Int, earned: Bool) -> String {
        "\(earned ? "🏅" : "🔒")  \(name)\n\(earned ? "Badge earned" : "Complete \(requirement) lessons")"
    }
}

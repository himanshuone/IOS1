import UIKit

final class LessonsViewController: UITableViewController {
    private let lessons = CourseRepository.shared.loadLessons()
    private let progress = ProgressStore.shared
    private var selectedLesson: Lesson?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Lessons"
        tableView.backgroundColor = Style.canvas
        tableView.separatorStyle = .none
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 92
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        lessons.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "LessonCell", for: indexPath) as! LessonCell
        let lesson = lessons[indexPath.row]
        cell.configure(lesson, complete: progress.isComplete(lesson))
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedLesson = lessons[indexPath.row]
        tableView.deselectRow(at: indexPath, animated: true)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == "showLesson",
              let destination = segue.destination as? LessonViewController,
              let lesson = selectedLesson else { return }
        destination.lesson = lesson
    }
}

final class LessonCell: UITableViewCell {
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var detailLabel: UILabel!
    @IBOutlet private weak var statusLabel: UILabel!

    func configure(_ lesson: Lesson, complete: Bool) {
        titleLabel.text = lesson.title
        detailLabel.text = lesson.summary
        statusLabel.text = complete ? "✓ Completed" : "• Ready to learn"
        statusLabel.textColor = complete ? Style.green : Style.muted
        accessibilityLabel = "\(lesson.title), \(complete ? "completed" : "ready to learn")"
    }
}

import UIKit

// MARK: - Main storyboard screen

final class ViewController: UIViewController {
    private let lessons = LessonCatalog.lessons
    private let progress = LearningProgress.shared

    @IBOutlet private weak var progressLabel: UILabel!
    @IBOutlet private weak var pointsLabel: UILabel!
    @IBOutlet private weak var streakLabel: UILabel!
    @IBOutlet private weak var progressBar: UIProgressView!
    @IBOutlet private weak var quoteLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Python in 30 Days"
        refreshProgress()
        DailyQuoteService.fetch { [weak self] quote in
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

// MARK: - Lessons table scene

final class LessonsViewController: UITableViewController {
    private let lessons = LessonCatalog.lessons
    private let progress = LearningProgress.shared
    private var selectedLesson: PythonLesson?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Lessons"
        tableView.backgroundColor = AppStyle.canvas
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
        cell.configure(lesson, completed: progress.isComplete(lesson))
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedLesson = lessons[indexPath.row]
        tableView.deselectRow(at: indexPath, animated: true)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == "showLesson",
              let destination = segue.destination as? LessonViewController,
              let row = tableView.indexPathForSelectedRow?.row,
              lessons.indices.contains(row) else { return }
        destination.lesson = selectedLesson ?? lessons[row]
    }
}

final class LessonCell: UITableViewCell {
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var detailLabel: UILabel!
    @IBOutlet private weak var statusLabel: UILabel!

    func configure(_ lesson: PythonLesson, completed: Bool) {
        titleLabel.text = lesson.title
        detailLabel.text = lesson.summary
        statusLabel.text = completed ? "✓ Completed" : "• Ready to learn"
        statusLabel.textColor = completed ? AppStyle.green : AppStyle.muted
        accessibilityLabel = "\(lesson.title), \(completed ? "completed" : "ready to learn")"
    }
}

// MARK: - Lesson and quiz scene

final class LessonViewController: UIViewController {
    var lesson: PythonLesson!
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

        for (index, button) in answerButtons.sorted(by: { $0.tag < $1.tag }).enumerated() {
            button.isHidden = index >= lesson.options.count
            if lesson.options.indices.contains(index) {
                button.setTitle(lesson.options[index], for: .normal)
            }
            button.titleLabel?.numberOfLines = 0
            button.contentHorizontalAlignment = .leading
            button.accessibilityHint = "Select this answer"
        }
    }

    @IBAction private func selectAnswer(_ sender: UIButton) {
        selectedAnswer = sender.tag
        for button in answerButtons {
            let isSelected = button.tag == sender.tag
            button.backgroundColor = isSelected ? AppStyle.mint : .secondarySystemGroupedBackground
            button.layer.borderWidth = isSelected ? 1 : 0
            button.layer.borderColor = AppStyle.green.cgColor
        }
        feedbackLabel.text = "Answer selected. Tap Check answer when you’re ready."
        feedbackLabel.textColor = AppStyle.muted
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

        let earned = LearningProgress.shared.complete(lesson)
        feedbackLabel.text = earned ? "Correct! Lesson complete — +25 points 🎉" : "Correct! You’ve already completed this lesson."
        feedbackLabel.textColor = AppStyle.green
        answerButtons.forEach { $0.isEnabled = false }
    }
}

// MARK: - Achievements scene

final class AchievementsViewController: UIViewController {
    private let progress = LearningProgress.shared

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
        let completed = progress.completedIDs.count
        levelLabel.text = "Level \(progress.level)"
        pointsLabel.text = "⭐  \(progress.points) points"
        streakLabel.text = "🔥  \(progress.streak)-day streak"
        completionLabel.text = "\(completed) of 30 lessons complete"
        firstBadgeLabel.text = badge("First Steps", requirement: 1, completed: completed)
        weekBadgeLabel.text = badge("Week One", requirement: 7, completed: completed)
        halfwayBadgeLabel.text = badge("Halfway Hero", requirement: 15, completed: completed)
        completeBadgeLabel.text = badge("Python Graduate", requirement: 30, completed: completed)
    }

    private func badge(_ name: String, requirement: Int, completed: Int) -> String {
        completed >= requirement ? "🏅  \(name)\nBadge earned" : "🔒  \(name)\nComplete \(requirement) lessons"
    }
}

// MARK: - Lesson data

struct PythonLesson: Decodable {
    let id: Int
    let title: String
    let summary: String
    let content: String
    let question: String
    let options: [String]
    let correctAnswer: Int
}

private enum LessonCatalog {
    static let lessons: [PythonLesson] = {
        guard let data = lessonJSON.data(using: .utf8),
              let lessons = try? JSONDecoder().decode([PythonLesson].self, from: data) else { return [] }
        return lessons
    }()

    private static let lessonJSON = #"""
[
 {"id":1,"title":"Day 1 · Meet Python","summary":"What Python is and how programs run","content":"Python is a readable programming language used for websites, automation, data science, and AI. A program is a set of instructions the computer follows.\n\nTry reading this line:\nprint(\"Hello, world!\")\n\nThe print function displays a value on the screen.","question":"What does print(\"Hello\") do?","options":["Displays Hello on the screen","Creates a variable","Repeats the program"],"correctAnswer":0},
 {"id":2,"title":"Day 2 · Variables","summary":"Give values a name","content":"A variable stores a value under a name. Python figures out the value's type for you.\n\nname = \"Maya\"\nage = 20\n\nUse print(name) to display the value.","question":"Which line stores 20 in age?","options":["age == 20","age = 20","20 = age"],"correctAnswer":1},
 {"id":3,"title":"Day 3 · Numbers & math","summary":"Work with integers and decimals","content":"Python supports integers and decimal numbers. You can add, subtract, multiply, and divide with +, -, *, and /.\n\nscore = 8 + 2\nprint(score)  # 10","question":"What is 7 * 3 in Python?","options":["21","73","10"],"correctAnswer":0},
 {"id":4,"title":"Day 4 · Text strings","summary":"Work with words and sentences","content":"Text values are called strings and are wrapped in quotes. Join strings with +, or use an f-string to insert a value.\n\nname = \"Sam\"\nprint(f\"Hi, {name}!\")","question":"Which is a string?","options":["42","\"hello\"","True"],"correctAnswer":1},
 {"id":5,"title":"Day 5 · Get user input","summary":"Make a program interactive","content":"input() pauses the program and reads what someone types. Its result is text, even when the user types a number.\n\nname = input(\"Your name? \")\nprint(name)","question":"What type of value does input() return?","options":["Text (a string)","Always an integer","A list"],"correctAnswer":0},
 {"id":6,"title":"Day 6 · Make decisions","summary":"Use if, elif, and else","content":"An if statement runs code only when a condition is true. Use indentation to show which lines belong to it.\n\nif score >= 10:\n    print(\"Great!\")\nelse:\n    print(\"Keep going\")","question":"Which keyword handles the other case?","options":["otherwise","else","then"],"correctAnswer":1},
 {"id":7,"title":"Day 7 · Comparisons","summary":"Compare values with conditions","content":"Comparisons produce True or False. Use == to check equality, != for not equal, and > or < for ordering.\n\n5 > 3  # True\n5 == 3 # False","question":"Which operator checks whether two values are equal?","options":["=","==","=>"],"correctAnswer":1},
 {"id":8,"title":"Day 8 · Lists","summary":"Keep values together","content":"A list holds an ordered collection. Items are separated by commas, and positions start at zero.\n\ncolors = [\"red\", \"blue\"]\nprint(colors[0])  # red","question":"What is the first list index?","options":["0","1","-1"],"correctAnswer":0},
 {"id":9,"title":"Day 9 · For loops","summary":"Repeat an action for each item","content":"A for loop visits each item in a collection. The indented body runs once for every item.\n\nfor color in [\"red\", \"blue\"]:\n    print(color)","question":"How many times does the loop body run?","options":["Once for each list item","Only if the list is empty","Forever"],"correctAnswer":0},
 {"id":10,"title":"Day 10 · While loops","summary":"Repeat while a condition is true","content":"A while loop repeats as long as its condition stays true. Update values inside the loop so it can eventually stop.\n\ncount = 0\nwhile count < 3:\n    count += 1","question":"When does a while loop stop?","options":["When its condition becomes false","After one line","When a variable is created"],"correctAnswer":0},
 {"id":11,"title":"Day 11 · Functions","summary":"Package reusable instructions","content":"Define a function with def. Call it by writing its name followed by parentheses.\n\ndef greet():\n    print(\"Hello!\")\n\ngreet()","question":"Which keyword defines a function?","options":["func","def","make"],"correctAnswer":1},
 {"id":12,"title":"Day 12 · Function inputs","summary":"Pass information into functions","content":"Parameters let a function receive information. Arguments are the values passed when you call it.\n\ndef greet(name):\n    print(f\"Hi, {name}\")\n\ngreet(\"Ari\")","question":"In greet(name), what is name?","options":["A parameter","A loop","A comment"],"correctAnswer":0},
 {"id":13,"title":"Day 13 · Return values","summary":"Send a result back","content":"return sends a result back to the code that called the function.\n\ndef double(number):\n    return number * 2\n\nresult = double(4)","question":"What does return do?","options":["Sends a result back","Prints automatically","Repeats a function"],"correctAnswer":0},
 {"id":14,"title":"Day 14 · Dictionaries","summary":"Look up values by key","content":"A dictionary stores key-value pairs. Use a key to look up its value.\n\nperson = {\"name\": \"Lee\", \"age\": 24}\nprint(person[\"name\"])","question":"How do you look up Lee's age?","options":["person[\"age\"]","person.age()","person(24)"],"correctAnswer":0},
 {"id":15,"title":"Day 15 · Tuples & sets","summary":"Explore two more collections","content":"Tuples are ordered and cannot be changed after creation. Sets contain unique values.\n\npoint = (3, 4)\ntags = {\"python\", \"learn\"}","question":"Which collection keeps only unique values?","options":["Set","Tuple","String"],"correctAnswer":0},
 {"id":16,"title":"Day 16 · Useful string tools","summary":"Clean and format text","content":"Strings have useful methods. strip() removes extra outer whitespace, and lower() makes letters lowercase.\n\nanswer = \" YES \".strip().lower()","question":"What does strip() remove?","options":["Whitespace at the ends","Every vowel","All spaces between words"],"correctAnswer":0},
 {"id":17,"title":"Day 17 · List tools","summary":"Add, remove, and count items","content":"Lists can grow and shrink. append() adds to the end; len() tells you how many items are present.\n\nitems = [\"pen\"]\nitems.append(\"book\")","question":"What does append() do?","options":["Adds an item to the end","Sorts a list","Deletes the list"],"correctAnswer":0},
 {"id":18,"title":"Day 18 · Modules","summary":"Use code written by others","content":"A module is a file of reusable Python code. Import one to use its functions.\n\nimport random\nprint(random.randint(1, 6))","question":"Which keyword brings in a module?","options":["include","import","using"],"correctAnswer":1},
 {"id":19,"title":"Day 19 · Errors & debugging","summary":"Find and fix mistakes","content":"An error message often points to the line that needs attention. Read it carefully, check spelling and indentation, then try again.","question":"What is a good first debugging step?","options":["Read the error message","Delete the whole program","Ignore indentation"],"correctAnswer":0},
 {"id":20,"title":"Day 20 · Handle exceptions","summary":"Respond to expected errors","content":"try and except let a program respond to an error instead of stopping unexpectedly.\n\ntry:\n    number = int(input(\"Number: \"))\nexcept ValueError:\n    print(\"Please enter digits\")","question":"Which block handles a matching error?","options":["except","finally only","repeat"],"correctAnswer":0},
 {"id":21,"title":"Day 21 · Read & write files","summary":"Save information between runs","content":"Use open() with a context manager to work with files. The with block closes the file for you.\n\nwith open(\"notes.txt\") as file:\n    text = file.read()","question":"Why use with open(...)?","options":["It closes the file safely","It encrypts the file","It creates a loop"],"correctAnswer":0},
 {"id":22,"title":"Day 22 · Comprehensions","summary":"Create lists in one expression","content":"A list comprehension builds a new list from an iterable.\n\nsquares = [n * n for n in range(4)]\n# [0, 1, 4, 9]","question":"What does range(4) produce?","options":["0, 1, 2, 3","1, 2, 3, 4","Only 4"],"correctAnswer":0},
 {"id":23,"title":"Day 23 · Classes & objects","summary":"Model things with your own types","content":"A class describes a kind of object. An object is one instance of that class.\n\nclass Pet:\n    pass\n\nmy_pet = Pet()","question":"What is my_pet here?","options":["An object","A module","A keyword"],"correctAnswer":0},
 {"id":24,"title":"Day 24 · Object properties","summary":"Store data on an object","content":"The __init__ method sets up a new object. self refers to that particular object.\n\nclass Pet:\n    def __init__(self, name):\n        self.name = name","question":"What does self refer to?","options":["The current object","The parent folder","A loop count"],"correctAnswer":0},
 {"id":25,"title":"Day 25 · Inheritance","summary":"Build on an existing class","content":"Inheritance lets a new class reuse or extend another class.\n\nclass Dog(Animal):\n    pass","question":"What does Dog(Animal) suggest?","options":["Dog inherits from Animal","Dog calls a function","Animal is a string"],"correctAnswer":0},
 {"id":26,"title":"Day 26 · Boolean logic","summary":"Combine conditions","content":"and is true when both sides are true. or is true when either side is true. not flips a Boolean value.","question":"When is A and B true?","options":["When both are true","When either is true","When both are false"],"correctAnswer":0},
 {"id":27,"title":"Day 27 · APIs & JSON","summary":"Exchange data with services","content":"APIs let programs exchange data. JSON is a common text format for that data. Python's json module can encode and decode it.","question":"What is JSON commonly used for?","options":["Representing data","Drawing windows","Looping forever"],"correctAnswer":0},
 {"id":28,"title":"Day 28 · Virtual environments","summary":"Keep project dependencies tidy","content":"A virtual environment gives a project its own place for installed packages, helping keep projects separate.","question":"Why use a virtual environment?","options":["To isolate project packages","To make a variable","To replace Python"],"correctAnswer":0},
 {"id":29,"title":"Day 29 · Mini project","summary":"Combine the ideas you learned","content":"Make a tiny quiz program: keep questions in a list, ask for an answer, compare it, and keep score. Break the project into small functions.","question":"What is a useful first step on a mini project?","options":["Break it into small parts","Write everything at once","Skip planning"],"correctAnswer":0},
 {"id":30,"title":"Day 30 · Keep learning","summary":"Celebrate and choose your next project","content":"You made it through 30 days! Review the topics that felt tricky, then build something small: a number guessing game, a study tracker, or a simple data report.","question":"What is a great next step?","options":["Build a small project","Forget what you learned","Never practice again"],"correctAnswer":0}
]
"""#
}

// MARK: - Saved progress and rewards

private final class LearningProgress {
    static let shared = LearningProgress()
    private let defaults = UserDefaults.standard
    private let completedKey = "python30.completedLessonIDs"
    private let pointsKey = "python30.totalPoints"
    private let streakKey = "python30.learningStreak"
    private let lastStudyKey = "python30.lastStudyDate"

    var completedIDs: Set<Int> { Set(defaults.array(forKey: completedKey) as? [Int] ?? []) }
    var points: Int { defaults.integer(forKey: pointsKey) }
    var level: Int { max(1, points / 100 + 1) }
    var streak: Int { defaults.integer(forKey: streakKey) }

    func isComplete(_ lesson: PythonLesson) -> Bool { completedIDs.contains(lesson.id) }

    @discardableResult
    func complete(_ lesson: PythonLesson) -> Bool {
        var completed = completedIDs
        guard completed.insert(lesson.id).inserted else { return false }
        defaults.set(Array(completed), forKey: completedKey)
        defaults.set(points + 25, forKey: pointsKey)
        updateStreak()
        return true
    }

    private func updateStreak() {
        let today = Calendar.current.startOfDay(for: Date())
        if let last = defaults.object(forKey: lastStudyKey) as? Date {
            let previous = Calendar.current.startOfDay(for: last)
            let days = Calendar.current.dateComponents([.day], from: previous, to: today).day ?? 0
            if days == 1 { defaults.set(streak + 1, forKey: streakKey) }
            else if days > 1 { defaults.set(1, forKey: streakKey) }
        } else {
            defaults.set(1, forKey: streakKey)
        }
        defaults.set(today, forKey: lastStudyKey)
    }
}

// MARK: - Web service

private enum DailyQuoteService {
    private struct Response: Decodable {
        let quote: String
        let author: String
    }

    static func fetch(completion: @escaping (String?) -> Void) {
        guard let url = URL(string: "https://dummyjson.com/quotes/random") else {
            DispatchQueue.main.async { completion(nil) }
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 10
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        URLSession.shared.dataTask(with: request) { data, response, error in
            guard error == nil,
                  let response = response as? HTTPURLResponse,
                  (200..<300).contains(response.statusCode),
                  let data else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            DispatchQueue.main.async {
                guard let result = try? JSONDecoder().decode(Response.self, from: data),
                      !result.quote.isEmpty else {
                    completion(nil)
                    return
                }
                completion("“\(result.quote)” — \(result.author)")
            }
        }.resume()
    }
}

// MARK: - Shared presentation style

private enum AppStyle {
    static let ink = UIColor(red: 0.10, green: 0.17, blue: 0.20, alpha: 1)
    static let green = UIColor(red: 0.10, green: 0.49, blue: 0.39, alpha: 1)
    static let mint = UIColor(red: 0.88, green: 0.95, blue: 0.91, alpha: 1)
    static let muted = UIColor.secondaryLabel
    static let canvas = UIColor.systemGroupedBackground
}

// MARK: - App entry point (kept in this file for the starter-project layout)

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
}

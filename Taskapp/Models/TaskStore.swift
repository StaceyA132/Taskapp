import Foundation
import Observation

/// Holds every task, saves each change to the device, and sorts tasks into groups for the screens.
@Observable
final class TaskStore {
    private(set) var tasks: [TaskItem] = []

    /// The current day. It is stored so the screens update when midnight passes.
    private(set) var today: Date

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let calendar: Calendar

    static let tasksKey = "savedTasks"
    static let unreadableKey = "savedTasks.unreadable"

    init(defaults: UserDefaults = .standard, calendar: Calendar = .current, today: Date = Date()) {
        self.defaults = defaults
        self.calendar = calendar
        self.today = today
        load()
    }

    // MARK: - Changes

    /// Adds a new task, or updates it if it is already in the list.
    func save(_ task: TaskItem) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index] = task
        } else {
            tasks.append(task)
        }
        persist()
    }

    func toggle(_ task: TaskItem) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].isComplete.toggle()
        persist()
    }

    func delete(_ task: TaskItem) {
        tasks.removeAll { $0.id == task.id }
        persist()
    }

    func refreshToday() {
        today = Date()
    }

    // MARK: - Groups

    var overdue: [TaskItem] {
        openTasks.filter { $0.dueDate < calendar.startOfDay(for: today) }
    }

    var dueToday: [TaskItem] {
        openTasks.filter { calendar.isDate($0.dueDate, inSameDayAs: today) }
    }

    var upcoming: [TaskItem] {
        openTasks.filter {
            $0.dueDate > today && !calendar.isDate($0.dueDate, inSameDayAs: today)
        }
    }

    /// Finished tasks, with the most recently finished first.
    var done: [TaskItem] {
        tasks.filter(\.isComplete).sorted {
            ($0.completedDate ?? .distantPast) > ($1.completedDate ?? .distantPast)
        }
    }

    /// Tasks due on one day, with unfinished tasks first.
    func tasks(on day: Date) -> [TaskItem] {
        let matching = tasks.filter { calendar.isDate($0.dueDate, inSameDayAs: day) }
        return matching.filter { !$0.isComplete } + matching.filter(\.isComplete)
    }

    func isOverdue(_ task: TaskItem) -> Bool {
        !task.isComplete && task.dueDate < calendar.startOfDay(for: today)
    }

    private var openTasks: [TaskItem] {
        tasks.filter { !$0.isComplete }.sorted {
            let first = calendar.startOfDay(for: $0.dueDate)
            let second = calendar.startOfDay(for: $1.dueDate)
            return first == second ? $0.createdDate < $1.createdDate : first < second
        }
    }

    // MARK: - Saving

    private func load() {
        guard let data = defaults.data(forKey: Self.tasksKey) else { return }
        do {
            tasks = try JSONDecoder().decode([TaskItem].self, from: data)
        } catch {
            // Keep a copy, because the next save would otherwise write over it.
            defaults.set(data, forKey: Self.unreadableKey)
        }
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(tasks) else { return }
        defaults.set(data, forKey: Self.tasksKey)
    }
}

// MARK: - Launch options for tests and screenshots

extension TaskStore {
    /// The normal store, or a separate one when a UI test starts the app, so that tests never touch real tasks.
    static func forLaunch() -> TaskStore {
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-uiTesting"), let defaults = UserDefaults(suiteName: "uiTesting") {
            if arguments.contains("-reset") {
                defaults.removePersistentDomain(forName: "uiTesting")
            }
            let store = TaskStore(defaults: defaults)
            if arguments.contains("-sampleTasks") {
                store.addSampleTasks()
            }
            return store
        }
        #endif
        return TaskStore()
    }

    #if DEBUG
    private func addSampleTasks() {
        func day(_ offset: Int) -> Date {
            Calendar.current.date(byAdding: .day, value: offset, to: Date()) ?? Date()
        }
        save(TaskItem(title: "Return library books", note: "Two are on the kitchen table", dueDate: day(-1)))
        save(TaskItem(title: "Finish the lab write-up", note: "Add the last chart and check the spelling", dueDate: day(0)))
        save(TaskItem(title: "Call the dentist", dueDate: day(0)))
        save(TaskItem(title: "Buy a birthday card", dueDate: day(1)))
        save(TaskItem(title: "Pay the phone bill", note: "Due before noon", dueDate: day(4)))
        var finished = TaskItem(title: "Water the plants", dueDate: day(0))
        finished.isComplete = true
        save(finished)
        var older = TaskItem(title: "Email the study group", dueDate: day(-2))
        older.isComplete = true
        save(older)
    }
    #endif
}

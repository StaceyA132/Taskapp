import XCTest
@testable import Taskapp

final class TaskStoreTests: XCTestCase {
    private let suite = "TaskStoreTests"
    private var defaults: UserDefaults!

    override func setUp() {
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
    }

    private func day(_ offset: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: offset, to: Date())!
    }

    func testTasksAreStillThereAfterReopening() {
        let task = TaskItem(title: "Read", note: "Chapter 3")
        TaskStore(defaults: defaults).save(task)
        XCTAssertEqual(TaskStore(defaults: defaults).tasks, [task])
    }

    func testEditingKeepsOneCopy() {
        let store = TaskStore(defaults: defaults)
        var task = TaskItem(title: "Read")
        store.save(task)
        task.title = "Read more"
        store.save(task)
        XCTAssertEqual(store.tasks.map(\.title), ["Read more"])
    }

    func testDeletingIsSaved() {
        let store = TaskStore(defaults: defaults)
        let task = TaskItem(title: "Read")
        store.save(task)
        store.delete(task)
        XCTAssertTrue(TaskStore(defaults: defaults).tasks.isEmpty)
    }

    func testTickingAndUnticking() {
        let store = TaskStore(defaults: defaults)
        store.save(TaskItem(title: "Read"))
        store.toggle(store.tasks[0])
        XCTAssertNotNil(store.tasks[0].completedDate)
        store.toggle(store.tasks[0])
        XCTAssertNil(store.tasks[0].completedDate)
    }

    func testTasksLandInTheRightGroup() {
        let store = TaskStore(defaults: defaults)
        for (title, offset) in [("Late", -1), ("Now", 0), ("Later", 3), ("Soon", 1)] {
            store.save(TaskItem(title: title, dueDate: day(offset)))
        }
        var finished = TaskItem(title: "Finished", dueDate: day(-1))
        finished.isComplete = true
        store.save(finished)

        XCTAssertEqual(store.overdue.map(\.title), ["Late"])
        XCTAssertEqual(store.dueToday.map(\.title), ["Now"])
        XCTAssertEqual(store.upcoming.map(\.title), ["Soon", "Later"])
        XCTAssertEqual(store.done.map(\.title), ["Finished"])
    }

    func testMovingATaskChangesItsDay() {
        let store = TaskStore(defaults: defaults)
        var task = TaskItem(title: "Read", dueDate: day(0))
        store.save(task)
        task.dueDate = day(2)
        store.save(task)
        XCTAssertTrue(store.tasks(on: day(0)).isEmpty)
        XCTAssertEqual(store.tasks(on: day(2)).map(\.title), ["Read"])
    }

    /// The original version of the app saved tasks in exactly this shape.
    func testReadsTasksSavedByTheOriginalApp() {
        let json = """
        [{"title":"Old task","note":"","dueDate":700000000,"isComplete":true,\
        "completedDate":700000100,"createdDate":699999999,"id":"ABC"}]
        """
        defaults.set(Data(json.utf8), forKey: TaskStore.tasksKey)
        let store = TaskStore(defaults: defaults)
        XCTAssertEqual(store.done.map(\.title), ["Old task"])
        XCTAssertEqual(store.tasks.first?.id, "ABC")
    }

    func testUnreadableDataIsKept() {
        let broken = Data("not tasks".utf8)
        defaults.set(broken, forKey: TaskStore.tasksKey)
        let store = TaskStore(defaults: defaults)
        store.save(TaskItem(title: "New"))
        XCTAssertEqual(defaults.data(forKey: TaskStore.unreadableKey), broken)
    }
}

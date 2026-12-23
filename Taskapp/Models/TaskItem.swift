import Foundation

/// One thing to do.
///
/// The property names are also the names used in the saved data, so renaming one
/// would make tasks saved by an older version of the app unreadable.
struct TaskItem: Codable, Identifiable, Equatable {
    var title: String
    var note: String?
    var dueDate: Date

    /// Ticking a task records when it was finished. Unticking it clears that date.
    var isComplete = false {
        didSet {
            guard isComplete != oldValue else { return }
            completedDate = isComplete ? Date() : nil
        }
    }

    private(set) var completedDate: Date?
    private(set) var createdDate = Date()
    private(set) var id = UUID().uuidString

    init(title: String, note: String? = nil, dueDate: Date = Date()) {
        self.title = title
        self.note = note
        self.dueDate = dueDate
    }
}

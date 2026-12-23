import SwiftUI

/// What the editor was opened for: a new task on a given day, or a task that already exists.
enum EditorTarget: Identifiable {
    case new(Date)
    case existing(TaskItem)

    var id: String {
        switch self {
        case .new: "new"
        case .existing(let task): task.id
        }
    }
}

struct TaskEditor: View {
    @Environment(TaskStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @FocusState private var titleIsFocused: Bool

    private let original: TaskItem?
    private let startDate: Date
    @State private var title: String
    @State private var note: String
    @State private var dueDate: Date
    @State private var isConfirmingDelete = false

    init(target: EditorTarget) {
        switch target {
        case .new(let day):
            original = nil
            startDate = day
            _title = State(initialValue: "")
            _note = State(initialValue: "")
            _dueDate = State(initialValue: day)
        case .existing(let task):
            original = task
            startDate = task.dueDate
            _title = State(initialValue: task.title)
            _note = State(initialValue: task.note ?? "")
            _dueDate = State(initialValue: task.dueDate)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 12) {
                        TextField("What needs doing?", text: $title, axis: .vertical)
                            .font(.title3.weight(.bold))
                            .focused($titleIsFocused)
                            .accessibilityIdentifier("titleField")
                        Divider()
                        TextField("Add a note", text: $note, axis: .vertical)
                            .lineLimit(2...6)
                            .accessibilityIdentifier("noteField")
                    }
                    .foregroundStyle(Theme.text)
                    .cardBackground()

                    DatePicker("Due date", selection: $dueDate, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .cardBackground()

                    if original != nil {
                        Button("Delete task", role: .destructive) { isConfirmingDelete = true }
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .confirmationDialog("Delete this task?", isPresented: $isConfirmingDelete,
                                                titleVisibility: .visible) {
                                Button("Delete", role: .destructive, action: delete)
                            }
                    }
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.paper)
            .navigationTitle(original == nil ? "New task" : "Edit task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(cleanTitle.isEmpty)
                }
            }
        }
        .tint(Theme.ink)
        .interactiveDismissDisabled(hasChanges)
        .onAppear { titleIsFocused = original == nil }
    }

    private var cleanTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var hasChanges: Bool {
        title != (original?.title ?? "") || note != (original?.note ?? "") || dueDate != startDate
    }

    private func save() {
        let cleanNote = note.trimmingCharacters(in: .whitespacesAndNewlines)
        var task = original ?? TaskItem(title: cleanTitle)
        task.title = cleanTitle
        task.note = cleanNote.isEmpty ? nil : cleanNote
        task.dueDate = dueDate
        withAnimation { store.save(task) }
        dismiss()
    }

    private func delete() {
        if let original {
            withAnimation { store.delete(original) }
        }
        dismiss()
    }
}

private extension View {
    func cardBackground() -> some View {
        padding(16)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

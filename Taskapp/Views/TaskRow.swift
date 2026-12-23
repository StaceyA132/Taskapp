import SwiftUI

/// A task card. Tapping the box ticks it, tapping the rest opens it for editing.
struct TaskRow: View {
    @Environment(TaskStore.self) private var store
    let task: TaskItem
    var showsDate = true
    let onEdit: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Button {
                withAnimation(.snappy) { store.toggle(task) }
            } label: {
                checkbox
                    .padding(.leading, 16)
                    .padding(.trailing, 12)
                    .padding(.vertical, 15)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(task.isComplete ? "Mark \(task.title) as not done" : "Mark \(task.title) as done")
            .accessibilityIdentifier("tick-\(task.title)")

            Button(action: onEdit) {
                details
                    .padding(.vertical, 16)
                    .padding(.trailing, 16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Opens the task for editing")
            .accessibilityIdentifier("task-\(task.title)")
        }
        .background(Theme.card.opacity(task.isComplete ? 0.55 : 1),
                    in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .sensoryFeedback(.success, trigger: task.isComplete) { _, isComplete in isComplete }
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                withAnimation { store.delete(task) }
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    private var checkbox: some View {
        RoundedRectangle(cornerRadius: 8, style: .continuous)
            .fill(task.isComplete ? Theme.ink : .clear)
            .strokeBorder(task.isComplete ? Theme.ink : Theme.muted, lineWidth: 2)
            .frame(width: 26, height: 26)
            .overlay {
                if task.isComplete {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .black))
                        .foregroundStyle(Theme.onInk)
                }
            }
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(task.title)
                .font(.body.weight(.semibold))
                .strikethrough(task.isComplete, color: Theme.ink)
                .foregroundStyle(task.isComplete ? Theme.muted : Theme.text)
            if let note = task.note, !note.isEmpty {
                Text(note)
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
                    .lineLimit(2)
            }
            if showsDate {
                Text(dueText)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(store.isOverdue(task) ? Theme.alert : Theme.muted)
                    .padding(.top, 2)
            }
        }
        .multilineTextAlignment(.leading)
    }

    private var dueText: String {
        let calendar = Calendar.current
        if calendar.isDate(task.dueDate, inSameDayAs: store.today) { return "Today" }
        if let tomorrow = calendar.date(byAdding: .day, value: 1, to: store.today),
           calendar.isDate(task.dueDate, inSameDayAs: tomorrow) { return "Tomorrow" }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: store.today),
           calendar.isDate(task.dueDate, inSameDayAs: yesterday) { return "Yesterday" }
        let sameYear = calendar.isDate(task.dueDate, equalTo: store.today, toGranularity: .year)
        let format = Date.FormatStyle.dateTime.weekday(.abbreviated).month(.abbreviated).day()
        return task.dueDate.formatted(sameYear ? format : format.year())
    }
}

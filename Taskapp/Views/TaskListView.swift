import SwiftUI

struct TaskListView: View {
    @Environment(TaskStore.self) private var store
    @State private var editor: EditorTarget?

    var body: some View {
        List {
            header.plainRow(top: 16, bottom: 14)
            section("Overdue", store.overdue, color: Theme.alert)
            section("Today", store.dueToday, showsDate: false)
            section("Coming up", store.upcoming)
            section("Done", store.done)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .contentMargins(.bottom, 90, for: .scrollContent)
        .background(Theme.paper)
        .overlay {
            if store.tasks.isEmpty { emptyMessage }
        }
        .overlay(alignment: .bottomTrailing) {
            AddButton { editor = .new(store.today) }
        }
        .sheet(item: $editor) { TaskEditor(target: $0) }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(store.today.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.muted)
            Text(headline)
                .font(Theme.heading(.largeTitle))
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("headline")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var headline: String {
        let count = store.overdue.count + store.dueToday.count
        if store.tasks.isEmpty { return "Your tasks" }
        return count == 0 ? "All clear today" : "\(count) to do today"
    }

    private var emptyMessage: some View {
        VStack(spacing: 8) {
            Text("Nothing here yet")
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.text)
            Text("Tap + to add your first task.")
                .foregroundStyle(Theme.muted)
        }
        .multilineTextAlignment(.center)
        .padding(40)
    }

    @ViewBuilder
    private func section(_ title: String, _ tasks: [TaskItem], color: Color = Theme.text,
                         showsDate: Bool = true) -> some View {
        if !tasks.isEmpty {
            Text(title)
                .font(.headline)
                .foregroundStyle(color)
                .accessibilityAddTraits(.isHeader)
                .plainRow(top: 14, bottom: 3)
            ForEach(tasks) { task in
                TaskRow(task: task, showsDate: showsDate) { editor = .existing(task) }
                    .plainRow()
            }
        }
    }
}

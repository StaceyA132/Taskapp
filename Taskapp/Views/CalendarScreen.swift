import SwiftUI

/// A month at a glance, with the tasks for the chosen day underneath.
struct CalendarScreen: View {
    @Environment(TaskStore.self) private var store
    @State private var selectedDay = Date()
    @State private var editor: EditorTarget?

    var body: some View {
        let dayTasks = store.tasks(on: selectedDay)
        List {
            MonthGrid(selectedDay: $selectedDay)
                .plainRow(top: 16, bottom: 8)

            Text(selectedDay.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                .font(.headline)
                .foregroundStyle(Theme.text)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("selectedDay")
                .plainRow(top: 14, bottom: 3)

            if dayTasks.isEmpty {
                Text("Nothing due. Tap + to add a task for this day.")
                    .foregroundStyle(Theme.muted)
                    .plainRow()
            }
            ForEach(dayTasks) { task in
                TaskRow(task: task, showsDate: false) { editor = .existing(task) }
                    .plainRow()
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .contentMargins(.bottom, 90, for: .scrollContent)
        .background(Theme.paper)
        .overlay(alignment: .bottomTrailing) {
            AddButton { editor = .new(selectedDay) }
        }
        .sheet(item: $editor) { TaskEditor(target: $0) }
    }
}

struct MonthGrid: View {
    @Environment(TaskStore.self) private var store
    @Binding var selectedDay: Date
    @State private var month = Date()

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 4) {
                Text(month.formatted(.dateTime.month(.wide).year()))
                    .font(Theme.heading(.title2))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("month")
                Spacer()
                arrow("chevron.left", label: "Previous month", offset: -1)
                arrow("chevron.right", label: "Next month", offset: 1)
            }

            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(Array(weekdays.enumerated()), id: \.offset) { _, name in
                    Text(name)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                        .accessibilityHidden(true)
                }
                ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                    if let day {
                        dayButton(day)
                    } else {
                        Color.clear.frame(height: 46)
                    }
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(16)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func arrow(_ symbol: String, label: String, offset: Int) -> some View {
        Button {
            month = calendar.date(byAdding: .month, value: offset, to: month) ?? month
        } label: {
            Image(systemName: symbol)
                .font(.body.weight(.bold))
                .foregroundStyle(Theme.ink)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private func dayButton(_ day: Date) -> some View {
        let isSelected = calendar.isDate(day, inSameDayAs: selectedDay)
        let isToday = calendar.isDate(day, inSameDayAs: store.today)
        let tasks = store.tasks(on: day)
        let hasOpenTask = tasks.contains { !$0.isComplete }
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)

        return Button {
            selectedDay = day
        } label: {
            VStack(spacing: 3) {
                Text(day.formatted(.dateTime.day()))
                    .font(.callout.weight(isSelected || isToday ? .heavy : .medium))
                    .foregroundStyle(isSelected ? Theme.onInk : isToday ? Theme.ink : Theme.text)
                Circle()
                    .fill(hasOpenTask ? Theme.tangerine : isSelected ? Theme.onInk : Theme.ink)
                    .frame(width: 6, height: 6)
                    .opacity(tasks.isEmpty ? 0 : 1)
            }
            .frame(maxWidth: .infinity, minHeight: 46)
            .background(isSelected ? Theme.ink : .clear, in: shape)
            .overlay { shape.strokeBorder(isToday && !isSelected ? Theme.ink : .clear, lineWidth: 2) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(day.formatted(.dateTime.weekday(.wide).month(.wide).day()))
        .accessibilityValue(description(of: tasks))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("day-\(calendar.component(.day, from: day))")
    }

    private func description(of tasks: [TaskItem]) -> String {
        guard !tasks.isEmpty else { return "No tasks" }
        let open = tasks.filter { !$0.isComplete }.count
        return open == 0 ? "All tasks done" : "\(open) to do"
    }

    /// Weekday letters, starting on whichever day the person's region starts the week.
    private var weekdays: [String] {
        let names = calendar.veryShortStandaloneWeekdaySymbols
        let start = calendar.firstWeekday - 1
        return Array(names[start...] + names[..<start])
    }

    /// The days of the month, with empty places before the 1st so it lands under the right weekday.
    private var days: [Date?] {
        guard let interval = calendar.dateInterval(of: .month, for: month),
              let range = calendar.range(of: .day, in: .month, for: month) else { return [] }
        let weekday = calendar.component(.weekday, from: interval.start)
        let blanks = (weekday - calendar.firstWeekday + 7) % 7
        let dates = range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: interval.start) }
        return Array(repeating: nil, count: blanks) + dates
    }
}

import SwiftUI

/// Daylight's day sheet (Batch P, polished to the approved preview): the day's title, then
/// JOURNAL (page cards and "+ Write", or a dashed "Write tonight's page"), TO-DO (round ticks,
/// time pills and an inline add field), CALENDAR (Apple Calendar events) and On this day.
/// Same data and actions as Classic's `DayPanel`; only the look and grouping differ.
struct DaylightDayPanel: View {
    let model: CalendarModel
    let zoomNamespace: Namespace.ID?
    let onTitleTap: () -> Void

    @Environment(DiaryStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(CalendarEvents.self) private var calendarEvents: CalendarEvents?
    @Environment(\.newItemRequest) private var request

    var body: some View {
        let day = model.selectedDay
        let today = store.today
        let entries = store.entries(on: day)
        let tasks = store.tasks(on: day)
        let events = calendarEvents?.events(on: day, calendar: store.calendar) ?? []

        VStack(alignment: .leading, spacing: Spacing.m) {
            title(day: day, today: today, tasks: tasks)
            VStack(alignment: .leading, spacing: Spacing.l) {
                journal(day: day, today: today, entries: entries)
                if store.showsTodo {
                    DaylightSection(title: "To-do") {
                        VStack(spacing: 0) {
                            ForEach(Array(tasks.enumerated()), id: \.element.id) { index, task in
                                DaylightTaskRow(task: task) { store.setCompleted(task, !task.isCompleted) }
                                    .staggeredAppear(index: entries.count + index)
                            }
                            DaylightTaskField(day: day)
                                .padding(.top, Spacing.xs)
                        }
                    }
                }
                if !events.isEmpty {
                    DaylightSection(title: "Calendar") {
                        ForEach(events) { DaylightEventCard(event: $0, day: day, calendar: store.calendar) }
                    }
                    .accessibilityIdentifier("day.calendarEvents")
                }
                OnThisDayCard(day: day)
            }
            .id(day)
        }
    }

    private func journal(day: DayKey, today: DayKey, entries: [Entry]) -> some View {
        DaylightSection(title: "Journal") {
            if !entries.isEmpty {
                Button { request?.send(.entry(day)) } label: {
                    Label("Write", systemImage: "plus")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.accentText)
                        .padding(.horizontal, 10)
                        .frame(height: 28)
                        .background(.daylightSoft, in: .capsule)
                        .frame(minHeight: Spacing.minHitTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(.pressable)
                .accessibilityLabel("Write a page")
            }
        } content: {
            if entries.isEmpty {
                DaylightWriteButton(day: day, isToday: day == today)
            } else {
                ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                    Button { request?.send(.openEntry(entry.id)) } label: {
                        DaylightPageRow(entry: entry)
                            .zoomSource(id: entry.id, in: zoomNamespace)
                    }
                    .accessibilityHint("Opens the page")
                    .buttonStyle(.pressable)
                    .entryActions(entry)
                    .staggeredAppear(index: index)
                }
            }
        }
    }

    private func title(day: DayKey, today: DayKey, tasks: [TaskItem]) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
            Button(action: onTitleTap) {
                Text(day.utcDate.formatted(Date.FormatStyle(timeZone: .gmt).weekday(.wide).day().month(.wide)))
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.daylightInk)
                    .multilineTextAlignment(.leading)
                    .contentTransition(.opacity)
                    .animation(FolioMotion.standard(reduceMotion: reduceMotion), value: day)
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Spacing.xs)
            if day != today || model.visibleMonth != today.monthKey {
                todayButton(today)
            } else {
                Text(summary(day: day, today: today, tasks: tasks))
                    .font(.footnote)
                    .foregroundStyle(.daylightLabel)
            }
        }
    }

    /// Daylight's Today pill lives here, not in the header: with the Profile button there, the
    /// header had no room and squeezed Today into an empty sliver that pushed the month down.
    private func todayButton(_ today: DayKey) -> some View {
        Button { model.goToToday(today, reduceMotion: reduceMotion) } label: {
            Text("Today")
                .font(.footnote.weight(.bold))
                .foregroundStyle(.accentText)
                .padding(.horizontal, Spacing.s)
                .frame(height: 30)
                .background(.daylightSoft, in: .capsule)
                .fixedSize()
                .frame(minHeight: Spacing.minHitTarget)
                .contentShape(.rect)
        }
        .buttonStyle(.pressable)
        .accessibilityLabel("Go to today")
        .accessibilityIdentifier("calendar.today")
        .transition(.opacity)
    }

    /// "Today", "Tomorrow", "Yesterday", else how many to-dos are left.
    private func summary(day: DayKey, today: DayKey, tasks: [TaskItem]) -> String {
        if day == today { return String(localized: "Today") }
        if day == today.adding(days: 1) { return String(localized: "Tomorrow") }
        if day == today.adding(days: -1) { return String(localized: "Yesterday") }
        let open = tasks.filter { !$0.isCompleted }.count
        guard open > 0 else { return "" }
        return String(AttributedString(localized: "^[\(open) to-do](inflect: true) left").characters)
    }
}

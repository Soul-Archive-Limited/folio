import SwiftUI

/// Daylight's day panel (Batch P): everything for the selected day in one place, under the
/// month — On this day, the day's Journal (or a dashed "Write a page"), its To-do with an
/// inline add field, and Apple Calendar events. Same cards, rows and actions as Classic's
/// `DayPanel`; only the grouping and the empty states differ.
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
        let categories = Dictionary(uniqueKeysWithValues: store.categories().map { ($0.id, $0) })
        let events = calendarEvents?.events(on: day, calendar: store.calendar) ?? []

        VStack(alignment: .leading, spacing: Spacing.l) {
            title(day: day, today: today)
            VStack(alignment: .leading, spacing: Spacing.l) {
                OnThisDayCard(day: day)
                DaylightSection(title: "Journal", icon: Image(.folioJournal), count: entries.isEmpty ? nil : pageCount(entries.count)) {
                    if entries.isEmpty {
                        DaylightWriteButton(day: day, isToday: day == today)
                    } else {
                        ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                            Button { request?.send(.openEntry(entry.id)) } label: {
                                EntryCard(entry: entry, category: entry.categoryID.flatMap { categories[$0] }, calendar: store.calendar)
                                    .zoomSource(id: entry.id, in: zoomNamespace)
                            }
                            .accessibilityHint("Opens the page")
                            .buttonStyle(.pressable)
                            .entryActions(entry)
                            .staggeredAppear(index: index)
                        }
                    }
                }
                DaylightSection(title: "To-do", icon: Image(.folioTodo), count: taskCount(tasks)) {
                    VStack(spacing: 0) {
                        ForEach(Array(tasks.enumerated()), id: \.element.id) { index, task in
                            DayTaskRow(task: task, tint: task.categoryID.flatMap { categories[$0]?.color.color } ?? .ink) {
                                store.setCompleted(task, !task.isCompleted)
                            }
                            .frame(minHeight: Spacing.minHitTarget)
                            .staggeredAppear(index: entries.count + index)
                            Divider().overlay(.hairline)
                        }
                        DaylightTaskField(day: day)
                    }
                    .padding(.horizontal, Spacing.s)
                    .padding(.vertical, Spacing.xxs)
                    .folioGlass(in: .rect(cornerRadius: Radius.card))
                }
                if !events.isEmpty {
                    DayEventsSection(events: events, day: day, calendar: store.calendar)
                }
            }
            .id(day)
        }
    }

    private func title(day: DayKey, today: DayKey) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
            Button(action: onTitleTap) {
                Text(day.utcDate.formatted(Date.FormatStyle(timeZone: .gmt).weekday(.wide).day().month(.wide)))
                    .folioFont(.title2)
                    .foregroundStyle(.ink)
                    .multilineTextAlignment(.leading)
                    .contentTransition(.opacity)
                    .animation(FolioMotion.standard(reduceMotion: reduceMotion), value: day)
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(.isHeader)
            if day == today {
                Text("Today")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, Spacing.xs)
                    .padding(.vertical, 3)
                    .background(.accentStrong, in: .capsule)
            }
            Spacer(minLength: 0)
        }
    }

    private func pageCount(_ count: Int) -> String {
        String(AttributedString(localized: "^[\(count) page](inflect: true)").characters)
    }

    private func taskCount(_ tasks: [TaskItem]) -> String? {
        guard !tasks.isEmpty else { return nil }
        let done = tasks.filter(\.isCompleted).count
        return String(localized: "\(done) of \(tasks.count) done")
    }
}

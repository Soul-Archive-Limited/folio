import SwiftUI

/// The selected day's entries and tasks, under the grid (SPEC §6.2).
struct DayPanel: View {
    let model: CalendarModel
    /// Entry cards are the source of the zoom into entry detail (SPEC §3.6).
    let zoomNamespace: Namespace.ID?
    let onTitleTap: () -> Void

    @Environment(DiaryStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(CalendarEvents.self) private var calendarEvents: CalendarEvents?
    @Environment(\.newItemRequest) private var request
    @Environment(\.appDesign) private var design

    var body: some View {
        // Daylight groups the same things as Journal / To-do / Calendar (Batch P).
        if design == .daylight {
            DaylightDayPanel(model: model, zoomNamespace: zoomNamespace, onTitleTap: onTitleTap)
        } else {
            classicBody
        }
    }

    @ViewBuilder private var classicBody: some View {
        let day = model.selectedDay
        let entries = store.entries(on: day)
        let tasks = store.tasks(on: day)
        let categories = Dictionary(uniqueKeysWithValues: store.categories().map { ($0.id, $0) })

        VStack(alignment: .leading, spacing: Spacing.m) {
            HStack {
                Button(action: onTitleTap) {
                    Text(day.utcDate.formatted(Date.FormatStyle(timeZone: .gmt).weekday(.wide).day().month(.wide)))
                        .folioFont(.title2)
                        .foregroundStyle(.ink)
                        .multilineTextAlignment(.leading)
                        // The title stays put and cross-fades; only the rows below re-enter.
                        .contentTransition(.opacity)
                        .animation(FolioMotion.standard(reduceMotion: reduceMotion), value: day)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
            }
            // New pages come from the floating + (tap = page for this day; Batch K removed the
            // second + that sat here).

            VStack(alignment: .leading, spacing: Spacing.m) {
                OnThisDayCard(day: day)
                if let events = calendarEvents?.events(on: day, calendar: store.calendar), !events.isEmpty {
                    DayEventsSection(events: events, day: day, calendar: store.calendar)
                }
                if entries.isEmpty && tasks.isEmpty {
                    DayPanelEmptyState(day: day)
                } else {
                    if !entries.isEmpty {
                        PanelSectionTitle(title: "Pages")
                        ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                            // Batch O (owner): a page opens in the half sheet over the calendar, like
                            // writing one, instead of a full-screen push; typing takes it full screen.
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
                    if !tasks.isEmpty {
                        PanelSectionTitle(title: "Tasks")
                        VStack(spacing: 0) {
                            ForEach(Array(tasks.enumerated()), id: \.element.id) { index, task in
                                DayTaskRow(task: task, tint: task.categoryID.flatMap { categories[$0]?.color.color } ?? .ink) {
                                    store.setCompleted(task, !task.isCompleted)
                                }
                                .staggeredAppear(index: entries.count + index)
                            }
                        }
                        .padding(.horizontal, Spacing.xs)
                        .folioGlass(in: .rect(cornerRadius: Radius.card))
                    }
                }
            }
            .id(day)
        }
    }
}

/// Small uppercase section heading.
struct PanelSectionTitle: View {
    let title: LocalizedStringKey

    var body: some View {
        Text(title)
            .folioFont(.caption)
            .foregroundStyle(.inkSecondary)
            .accessibilityAddTraits(.isHeader)
    }
}

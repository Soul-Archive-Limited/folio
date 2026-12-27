import SwiftUI

/// A day in Atlas, full screen (Batch P): the day's photo blurred behind everything, the date
/// as big type, its pages as cards you swipe through, then On this day, its to-dos (with the
/// same inline add as Daylight) and Apple Calendar events. "One more line" at the foot adds a
/// page without opening a sheet. Pages open in the same half sheet as everywhere else.
struct AtlasDayView: View {
    let day: DayKey

    @Environment(DiaryStore.self) private var store
    @Environment(CalendarEvents.self) private var calendarEvents: CalendarEvents?
    @Environment(\.newItemRequest) private var request

    var body: some View {
        let entries = store.entries(on: day)
        let tasks = store.tasks(on: day)
        let categories = Dictionary(uniqueKeysWithValues: store.categories().map { ($0.id, $0) })
        let events = calendarEvents?.events(on: day, calendar: store.calendar) ?? []
        let backdropPhoto = entries.lazy.compactMap { $0.orderedPhotos.first?.id }.first

        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.l) {
                header(entries: entries, tasks: tasks)
                ScrollView(.horizontal) {
                    HStack(spacing: Spacing.s) {
                        ForEach(entries) { entry in
                            Button { request?.send(.openEntry(entry.id)) } label: {
                                AtlasPageCard(entry: entry, calendar: store.calendar)
                            }
                            .buttonStyle(.pressable)
                            .accessibilityHint("Opens the page")
                            .entryActions(entry, swipes: false, cornerRadius: 26)
                        }
                        addPageCard
                    }
                    .scrollTargetLayout()
                    .padding(.horizontal, Spacing.sideMargin)
                    .padding(.vertical, Spacing.xs)
                }
                .scrollTargetBehavior(.viewAligned)
                .scrollIndicators(.hidden)
                VStack(alignment: .leading, spacing: Spacing.l) {
                    OnThisDayCard(day: day)
                    if store.showsTodo {
                        DaylightSection(title: "To-do") {
                            VStack(spacing: 0) {
                                ForEach(tasks) { task in
                                    DayTaskRow(task: task, tint: task.categoryID.flatMap { categories[$0]?.color.color } ?? .ink) {
                                        store.setCompleted(task, !task.isCompleted)
                                    }
                                    .frame(minHeight: Spacing.minHitTarget)
                                    Divider().overlay(.hairline)
                                }
                                DaylightTaskField(day: day)
                            }
                            .padding(.horizontal, Spacing.s)
                            .padding(.vertical, Spacing.xxs)
                            .folioGlass(in: .rect(cornerRadius: Radius.card))
                        }
                    }
                    if !events.isEmpty {
                        DayEventsSection(events: events, day: day, calendar: store.calendar)
                    }
                }
                .padding(.horizontal, Spacing.sideMargin)
            }
            .padding(.bottom, 96)
            .readableWidth(760)
        }
        .scrollDismissesKeyboard(.interactively)
        // A bar, not a plain inset (iOS 26): the page scrolls away under the system's edge
        // blur, so the line field never sits on top of readable text.
        .safeAreaBar(edge: .bottom) {
            AtlasLineBar(day: day)
                .padding(.horizontal, Spacing.m)
                .padding(.bottom, Spacing.xs)
        }
        .scrollEdgeEffectStyle(.hard, for: .bottom)
        .background { backdrop(photoID: backdropPhoto) }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
    }

    private func header(entries: [Entry], tasks: [TaskItem]) -> some View {
        let isToday = day == store.today
        return VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(day.utcDate.formatted(.heading().weekday(.wide)) + (isToday ? " · " + String(localized: "Today") : ""))
                .folioFont(.callout)
                .foregroundStyle(.inkSecondary)
            Text(title)
                .font(.system(size: 56, weight: .semibold))
                .tracking(-2)
                .lineSpacing(-6)
                .foregroundStyle(LinearGradient(colors: [.ink, .ink.opacity(0.55)], startPoint: .top, endPoint: .bottom))
                .lineLimit(2)
                .minimumScaleFactor(0.5)
                .accessibilityAddTraits(.isHeader)
                .accessibilityLabel(day.utcDate.formatted(Date.FormatStyle(timeZone: .gmt).weekday(.wide).day().month(.wide).year()))
            Text(meta(entries: entries, tasks: tasks))
                .folioFont(.callout)
                .foregroundStyle(.inkSecondary)
        }
        .padding(.horizontal, Spacing.sideMargin)
        .padding(.top, Spacing.xs)
    }

    /// "December" over "8th": an ordinal where dates have one, otherwise the plain day ("8", "8日").
    private var title: String {
        let month = day.utcDate.formatted(.heading().month(.wide))
        let hasOrdinal = ["en", "de"].contains(Locale.current.language.languageCode?.identifier)
        let number = hasOrdinal
            ? NumberFormatter.localizedString(from: NSNumber(value: day.day), number: .ordinal)
            : day.utcDate.formatted(.heading().day())
        return "\(month)\n\(number)"
    }

    private func meta(entries: [Entry], tasks: [TaskItem]) -> String {
        var parts: [String] = []
        parts.append(entries.isEmpty
                     ? String(localized: "No pages yet")
                     : String(AttributedString(localized: "^[\(entries.count) page](inflect: true)").characters))
        if !tasks.isEmpty {
            parts.append(String(localized: "\(tasks.filter(\.isCompleted).count) of \(tasks.count) to-dos done"))
        }
        return parts.joined(separator: " · ")
    }

    private var addPageCard: some View {
        Button { request?.send(.entry(day)) } label: {
            VStack(spacing: Spacing.xs) {
                Image(.folioPageNew).font(.title2)
                Text("Add a page").font(.subheadline.weight(.semibold))
                Text("Photos, mood, place").font(.caption).foregroundStyle(.inkSecondary)
            }
            .foregroundStyle(.ink)
            .frame(width: 130, height: 290)
            .background {
                RoundedRectangle(cornerRadius: 26).strokeBorder(.inkTertiary, style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
            }
            .contentShape(.rect(cornerRadius: 26))
        }
        .buttonStyle(.pressable)
        .accessibilityIdentifier("atlas.addPage")
    }

    @ViewBuilder private func backdrop(photoID: UUID?) -> some View {
        ZStack {
            AtlasBackdrop()
            if let photoID {
                FullPhotoImage(photoID: photoID, rendition: .display, maxPixel: 400)
                    .blur(radius: 40)
                    .saturation(1.3)
                    .opacity(0.55)
                    .overlay {
                        LinearGradient(colors: [.atlasBase.opacity(0.2), .atlasBase.opacity(0.65), .atlasBase.opacity(0.95)],
                                       startPoint: .top, endPoint: .bottom)
                    }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

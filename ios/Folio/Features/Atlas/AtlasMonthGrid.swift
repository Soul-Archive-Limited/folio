import SwiftUI

/// Atlas's month as a contact sheet (Batch P): one square per day — its photo, or a faint
/// tile — drawn by the same `DayCell` as the calendar, so task marks, events, celebrations,
/// the long-press menu and VoiceOver labels are all the same. Days outside the month are
/// left blank. Tapping a day opens it full screen.
struct AtlasMonthGrid: View {
    @Bindable var model: CalendarModel
    let firstWeekday: Int
    let width: Double
    let zoom: Namespace.ID

    @Environment(DiaryStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(PreferenceKeys.showPhotoTiles) private var showsPhotoTiles = true
    @Environment(TourModel.self) private var tour: TourModel?
    @Environment(CalendarEvents.self) private var events: CalendarEvents?

    static let gap: Double = 5

    var body: some View {
        let month = model.visibleMonth
        let days = month.gridDays(firstWeekday: firstWeekday)
        let rows = Int((Double(days.lastIndex { $0.monthKey == month } ?? 34) / 7).rounded(.down)) + 1
        let markers = store.markers(for: month, firstWeekday: firstWeekday)
        let today = store.today
        let size = max((width - Self.gap * 6) / 7, 20)
        let categoryColors = Dictionary(uniqueKeysWithValues: store.categories().map { ($0.id, $0.color.color) })
        let eventDays = events?.days(in: month) ?? []

        VStack(spacing: Self.gap) {
            ForEach(0..<rows, id: \.self) { row in
                HStack(spacing: Self.gap) {
                    ForEach(days[(row * 7)..<(row * 7 + 7)], id: \.self) { day in
                        if day.monthKey == month {
                            DayCell(
                                state: DayCellState(day: day, marker: markers[day], isToday: day == today, isSelected: false,
                                                    isInMonth: true, matchesFilter: model.matchesFilter(markers[day]),
                                                    showsPhotoTiles: showsPhotoTiles, hasEvents: eventDays.contains(day)),
                                size: size,
                                categoryColor: { $0.flatMap { categoryColors[$0] } ?? .inkSecondary },
                                onTap: { open(day) }
                            )
                            .matchedTransitionSource(id: day, in: zoom)
                            .contextMenu { DayContextMenu(day: day) }
                            .modifier(AtlasTodayAnchor(isToday: day == today, tour: tour))
                        } else {
                            Color.clear.frame(width: size, height: size).accessibilityHidden(true)
                        }
                    }
                }
            }
        }
        .id(month)
        .transition(.opacity)
        .animation(FolioMotion.standard(reduceMotion: reduceMotion), value: month)
        .tourAnchor(.month, tour)
        .designGuideAnchor(.month)
    }

    private func open(_ day: DayKey) {
        model.select(day, reduceMotion: reduceMotion)
        // During the tour the tap only selects, so the next step's "+" stays on screen.
        if tour?.isRunning == true {
            tour?.didSelectDay()
        } else {
            model.openDay = day
        }
    }
}

/// Tour step 2 points at today's square.
private struct AtlasTodayAnchor: ViewModifier {
    let isToday: Bool
    let tour: TourModel?

    func body(content: Content) -> some View {
        if isToday { content.tourAnchor(.tapDay, tour) } else { content }
    }
}

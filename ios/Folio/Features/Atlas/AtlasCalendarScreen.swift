import SwiftUI

/// Atlas's home (Batch P): your month as photographs. The month's cover with its whole name,
/// a contact sheet of days, Today and On this day. A day opens full screen (`AtlasDayView`),
/// zooming out of its square. Search, the Jump sheet, the filter, the "+" and the tour work as
/// in Classic; the model is the same `CalendarModel`, so widgets and links land here too.
struct AtlasCalendarScreen: View {
    @Bindable var model: CalendarModel

    @Environment(DiaryStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var gridWidth: Double = 350
    @Namespace private var zoom
    @Namespace private var entryZoom

    var body: some View {
        NavigationStack(path: $model.path) {
            Group {
                if dynamicTypeSize.isAccessibilitySize {
                    // At the largest text sizes the month becomes a list, as in Classic.
                    AccessibleMonthList(model: model, onTitleTap: { model.showsJumpSheet = true })
                } else {
                    content
                }
            }
            .background { AuraBackground() }
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(item: $model.openDay) { day in
                AtlasDayView(day: day)
                    .navigationTransition(.zoom(sourceID: day, in: zoom))
            }
            .navigationDestination(for: UUID.self) { id in
                EntryDetailView(entryID: id)
                    .navigationTransition(.zoom(sourceID: id, in: entryZoom))
            }
        }
        .sheet(isPresented: $model.showsJumpSheet) { JumpSheet(model: model) }
        .sheet(isPresented: $model.showsSearch) { SearchSheet() }
        .onChange(of: model.visibleMonthID) { _, id in
            if let id { model.monthDidChange(to: MonthKey(year: 0, month: id + 1)) }
        }
        .folioHaptic(.selection, trigger: model.selectionHapticCount)
    }

    private var content: some View {
        let firstWeekday = store.settings().firstWeekday ?? store.calendar.firstWeekday
        return ScrollView {
            VStack(alignment: .leading, spacing: Spacing.m) {
                AtlasMonthHero(model: model, firstWeekday: firstWeekday)
                    .designGuideAnchor(.cover)
                AtlasCoachTip()
                VStack(spacing: Spacing.xs) {
                    AtlasWeekdayLetters(firstWeekday: firstWeekday)
                    AtlasMonthGrid(model: model, firstWeekday: firstWeekday, width: gridWidth, zoom: zoom)
                }
                .onGeometryChange(for: Double.self) { $0.size.width } action: { gridWidth = $0 }
                AtlasTodayRow { model.openDay = store.today }
                OnThisDayCard(day: store.today)
            }
            // The same side margin as every other screen (owner review, December 2026).
            .padding(.horizontal, Spacing.sideMargin)
            .padding(.top, Spacing.xs)
            .padding(.bottom, FloatingButtonMetrics.clearance + Spacing.l)
            .readableWidth(620)
        }
        .scrollIndicators(.hidden)
    }
}

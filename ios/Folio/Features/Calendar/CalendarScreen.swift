import SwiftUI

/// The opening screen (SPEC §6.2): month grid over the aura, with the selected day's pages
/// and tasks underneath. Scrolling the panel up collapses the grid to the selected week,
/// tracking the finger 1:1.
struct CalendarScreen: View {
    @Bindable var model: CalendarModel

    @Environment(DiaryStore.self) private var store
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.appDesign) private var design
    @State private var width: Double = 402
    @State private var scrollPosition = ScrollPosition(edge: .top)
    @State private var viewportHeight: Double = 600
    /// How far the day panel is pulled down past its top; past `searchPull` a release opens
    /// search (Batch J). Only changes while pulling, so ordinary scrolling never touches it.
    @State private var pullDistance: Double = 0
    @State private var searchArmed = false
    @State private var searchArmCount = 0
    private static let searchPull: Double = 72
    @Namespace private var entryZoom

    var body: some View {
        if sizeClass == .regular && !dynamicTypeSize.isAccessibilitySize {
            CalendarSplitView(model: model)
        } else {
            compactBody
        }
    }

    private var compactBody: some View {
        NavigationStack(path: $model.path) {
            Group {
                if dynamicTypeSize.isAccessibilitySize {
                    AccessibleMonthList(model: model, onTitleTap: { model.showsJumpSheet = true })
                } else {
                    standardLayout
                }
            }
            .background {
                AuraBackground(month: model.visibleMonth.month)
                    .overlay {
                        if design == .daylight {
                            DaylightPhotoSky(photoID: AtlasCover.photoID(for: model.visibleMonth, store: store, firstWeekday: firstWeekday))
                        }
                    }
            }
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                EntryDetailView(entryID: id)
                    .navigationTransition(.zoom(sourceID: id, in: entryZoom))
            }
        }
        .sheet(isPresented: $model.showsJumpSheet) {
            JumpSheet(model: model)
        }
        .sheet(isPresented: $model.showsSearch) { SearchSheet() }
        #if DEBUG
        .task { if DebugLaunchOptions.searchText != nil, DebugLaunchOptions.string("FolioTab") == nil { model.showsSearch = true } }
        // `-FolioCelebrate bloom|settle|tasksDone` plays one on the selected day, every 2.5 s (recordings, Batch N).
        .task {
            guard let raw = DebugLaunchOptions.string("FolioCelebrate") else { return }
            let kind: Celebration.Kind = raw == "settle" ? .settle : raw == "tasksDone" ? .tasksDone : .bloom
            for _ in 0..<4 {
                try? await Task.sleep(for: .milliseconds(2500))
                store.celebrate(kind, on: model.selectedDay)
            }
        }
        #endif
    }

    private var standardLayout: some View {
        let layout = CalendarLayout(width: width)
        let firstWeekday = firstWeekday
        return VStack(spacing: Spacing.s) {
            CalendarHeader(model: model, onTitleTap: titleTapped)
            WeekdayRow(firstWeekday: firstWeekday, layout: layout)
                .padding(.horizontal, Spacing.sideMargin)
            ScrollViewReader { proxy in
            ZStack(alignment: .top) {
                ScrollView {
                    DayPanel(model: model, zoomNamespace: entryZoom, onTitleTap: expand)
                        .padding(.horizontal, Spacing.sideMargin)
                        .padding(.top, Spacing.m)
                        .padding(.bottom, Spacing.m)
                        // Short days still need room to collapse the grid all the way: the
                        // furthest offset is contentHeight − viewport (viewport excludes the margin).
                        .frame(maxWidth: .infinity, minHeight: viewportHeight + layout.collapseDistance, alignment: .topLeading)
                        .modifier(DaylightSheetSurface(isOn: design == .daylight))
                        .designGuideAnchor(.day)
                }
                .contentMargins(.top, layout.fullGridHeight, for: .scrollContent)
                .contentMargins(.top, layout.fullGridHeight, for: .scrollIndicators)
                .scrollPosition($scrollPosition)
                .scrollTargetBehavior(CollapseSnapBehavior(distance: layout.collapseDistance, topInset: layout.fullGridHeight))
                .onScrollGeometryChange(for: Double.self) { geometry in
                    geometry.contentOffset.y + geometry.contentInsets.top
                } action: { _, offset in
                    let pull = max(-offset, 0)
                    if pull != pullDistance { pullDistance = pull }
                    if pull > Self.searchPull, !searchArmed {
                        searchArmed = true
                        searchArmCount += 1
                    }
                    let progress = min(max(offset / layout.collapseDistance, 0), 1)
                    // Scrolling the panel past the collapse must not wake the grid each frame.
                    if progress != model.collapseProgress { model.collapseProgress = progress }
                }
                // The target behaviour covers flicks and releases. A scroll that stops without
                // one (a tap that catches a deceleration, the panel's content changing height
                // under it) used to leave the month half-collapsed: settle it here.
                .onScrollPhaseChange { old, phase in
                    // Pull down and let go: search (Batch J).
                    if old == .interacting, searchArmed {
                        searchArmed = false
                        if pullDistance > Self.searchPull { model.showsSearch = true }
                    }
                    guard phase == .idle else { return }
                    settleCollapse(layout: layout)
                }
                .onScrollGeometryChange(for: Double.self) { $0.containerSize.height } action: { _, height in
                    viewportHeight = height
                }
                // The panel runs down to the tab bar — nothing full-width sits behind the "+"
                // (owner's test, Batch I) — and its last row can scroll fully clear of it.
                .contentMargins(.bottom, FloatingButtonMetrics.clearance + Spacing.s, for: .scrollContent)
                PullToSearchHint(progress: pullDistance / Self.searchPull)
                    .padding(.top, layout.fullGridHeight + Spacing.xs)
                CalendarGridArea(model: model, layout: layout, firstWeekday: firstWeekday)
            }
            .environment(\.revealInScroll, ScrollReveal { id in
                withAnimation(FolioMotion.standard(reduceMotion: reduceMotion)) { proxy.scrollTo(id, anchor: .bottom) }
            })
            }
        }
        .folioHaptic(.selection, trigger: searchArmCount)
        .onChange(of: model.expandRequests) { expand() }
        .padding(.top, Spacing.xs)
        .onGeometryChange(for: Double.self) { $0.size.width } action: { width = $0 }
        #if DEBUG
        .task {
            guard DebugLaunchOptions.startsCollapsed else { return }
            try? await Task.sleep(for: .milliseconds(1800))
            withAnimation { scrollPosition.scrollTo(y: layout.collapseDistance) }
        }
        #endif
    }

    private var firstWeekday: Int {
        store.settings().firstWeekday ?? store.calendar.firstWeekday
    }

    private func settleCollapse(layout: CalendarLayout) {
        let progress = model.collapseProgress * layout.collapseDistance
        let rest = CollapseSnapBehavior.restingProgress(progress, distance: layout.collapseDistance)
        guard rest != progress else { return }
        withAnimation(FolioMotion.interactive(reduceMotion: reduceMotion)) {
            scrollPosition.scrollTo(y: rest)
        }
    }

    private func titleTapped() {
        if model.collapseProgress > 0.001 { expand() } else { model.showsJumpSheet = true }
    }

    /// Scroll to top re-expands the grid (SPEC §6.2).
    private func expand() {
        withAnimation(FolioMotion.interactive(reduceMotion: reduceMotion)) {
            scrollPosition.scrollTo(edge: .top)
        }
    }
}

#if DEBUG
#Preview("Light") {
    let store = PreviewData.previewStore()
    CalendarScreen(model: CalendarModel(today: store.today))
        .environment(store)
}

#Preview("Dark") {
    let store = PreviewData.previewStore()
    CalendarScreen(model: CalendarModel(today: store.today))
        .environment(store)
        .preferredColorScheme(.dark)
}
#endif

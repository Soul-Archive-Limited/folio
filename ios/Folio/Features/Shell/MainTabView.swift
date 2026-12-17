import SwiftUI

/// The four main tabs (SPEC §2). iPhone draws Folio's own glass tab bar (`FolioTabBar`, owner's
/// reference, December 2026); iPad keeps the system sidebar.
struct MainTabView: View {
    @Environment(DiaryStore.self) private var store
    @Environment(TourModel.self) private var tour: TourModel?
    @Environment(SyncEngine.self) private var sync
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.appDesign) private var design
    @State private var selection: AppTab = .calendar
    @State private var calendar: CalendarModel?
    @State private var journal = JournalModel()
    @State private var requester = NewItemRequester()
    @State private var toasts = ToastCenter()
    @State private var router = TabRouter()
    /// A draft left from before a full close (cold launch); cleared once resumed or discarded.
    @State private var launchDraft: ComposerDraft?
    /// A `folio://` link that arrived before the calendar was ready (cold launch from a widget).
    @State private var pendingRoute: FolioRoute?
    /// Batch P: the one-time "two new looks" sheet, and later the "which do you prefer?" one.
    @State private var showsDesignIntro = false
    @State private var showsDesignFeedback = false
    /// Daylight and Atlas: the Add sheet from the "+" circle, and what was picked in it.
    @State private var showsAddChooser = false
    @State private var chosenAdd: NewItemRequest?
    /// Daylight and Atlas: Profile as a sheet, opened from the calendar.
    @State private var showsProfile = false
    @State private var profileStartPage: ProfilePage?
    /// The once-per-design guide, and the design waiting for it (Batch P polish).
    @State private var designGuide = DesignGuideModel()
    @State private var guidePending: AppDesign?
    @Environment(\.designGuideHold) private var guideHold
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var tabBarLayout = TabBarLayout()

    var body: some View {
        TabView(selection: tabSelection) {
            Tab("Calendar", image: "folio.calendar", value: .calendar) {
                if let calendar {
                    let isRoot = calendar.path.isEmpty && calendar.openDay == nil
                    calendarHome(calendar)
                        .overlay(alignment: .bottom) {
                            if let launchDraft, isRoot, requester.pending == nil {
                                DraftResumePill(draft: launchDraft,
                                                onResume: { requester.send(.resumeDraft); self.launchDraft = nil },
                                                onDiscard: discardLaunchDraft)
                                    .padding(.trailing, FloatingButtonMetrics.clearance)
                                    .padding(.horizontal, Spacing.sideMargin)
                                    .padding(.bottom, Spacing.m + 4)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .transition(.move(edge: .bottom).combined(with: .opacity))
                            }
                        }
                        .animation(FolioMotion.standard(), value: launchDraft == nil)
                        .toastHost(toasts)
                }
            }
            Tab("Journal", image: "folio.journal", value: .journal) {
                JournalScreen(model: journal)
                    .toastHost(toasts)
            }
            // No "+" on To-do: the full-width quick-add bar has its own expand button, and the
            // toast rides above that bar (owner review, Batch B).
            Tab("To-do", image: "folio.todo", value: .todo) {
                TodoScreen()
            }
            // Daylight and Atlas: the evening check-in (Batch P).
            if design.hasTonightTab {
                Tab("Tonight", systemImage: "moon.stars", value: .tonight) {
                    TonightScreen()
                        .toastHost(toasts)
                }
            }
            if design.hasProfileTab {
                Tab("Profile", image: "folio.profile", value: .profile) {
                    ProfileView()
                        .toastHost(toasts)
                }
            }
            // iPad: "+" as its own circle beside the system bar, in every design. The search role
            // is what gives it that place; it never becomes the selected tab. (iPhone draws its
            // own "+" in `FolioTabBar`.)
            Tab("Add", systemImage: "plus", value: .add, role: .search) {
                Color.clear
            }
        }
        // iPad: the tabs become a sidebar (SPEC §6.16); iPhone keeps the tab bar.
        .tabViewStyle(.sidebarAdaptable)
        // Folio's own bar doesn't shrink on scroll; iPad's sidebar never had a bar to shrink.
        .tabBarMinimizeBehavior(!usesFolioBar && selection.minimisesTabBar ? .onScrollDown : .never)
        .background { SystemTabBarConcealer(isConcealed: usesFolioBar).allowsHitTesting(false).accessibilityHidden(true) }
        .overlay { if usesFolioBar { folioTabBar } }
        .overlay { SheetBackdropDim(isVisible: requester.pending != nil) }
        // A light tap with every celebration (Batch N), wherever it happens.
        .sensoryFeedback(.impact(weight: .light, intensity: 0.7), trigger: store.celebration?.id)
        .tourHost(.main, tour)
        .environment(\.designGuide, designGuide)
        .overlay { DesignGuideOverlay(guide: designGuide) }
        // The bar, the tour and the guide share where the bar's parts are.
        .environment(tabBarLayout)
        .task(id: guideMoment) { await startDesignGuide() }
        .onChange(of: design, initial: true) { _, design in adapt(to: design) }
        .onAppear {
            connectTour()
            // Sync's own notices ("Signed out…") use the app's toasts.
            sync.toasts = toasts
        }
        .onChange(of: requester.pending?.id) { old, new in
            if new != nil { tour?.didOpenComposer() } else if old != nil { tour?.didCloseComposer() }
        }
        .environment(\.newItemRequest, requester)
        .environment(\.openProfile, !design.hasProfileTab ? ProfileAction { showsProfile = true } : nil)
        .sheet(isPresented: $showsProfile) {
            ProfileView(initialPage: profileStartPage)
                .environment(\.closeProfile, ProfileAction { showsProfile = false; profileStartPage = nil })
                .toastHost(toasts)
                .environment(toasts)
        }
        .environment(\.tabRouter, router)
        .onChange(of: router.pending) { _, destination in
            if let destination { route(to: destination) }
        }
        .environment(toasts)
        .sheet(isPresented: $showsAddChooser, onDismiss: presentChosenAdd) {
            AddChooserSheet(day: addDay) { chosenAdd = $0 }
        }
        .sheet(isPresented: $showsDesignIntro) { DesignIntroSheet() }
        .sheet(isPresented: $showsDesignFeedback) { DesignFeedbackSheet().environment(toasts) }
        .task { await offerDesignIntro() }
        .onChange(of: design) { DesignUsage().record(design, on: store.today) }
        // Shared to Folio from other apps while it was away (Batch J).
        .onChange(of: scenePhase, initial: true) { _, phase in
            guard phase == .active else { return }
            DesignUsage().record(design, on: store.today)
            if DesignUsage().shouldAskForFeedback(now: AppClock.now), requester.pending == nil, tour?.isRunning != true {
                showsDesignFeedback = true
            }
            Task {
                let added = await ShareInboxImporter.importPending(into: store)
                if added > 0 { toasts.show(ToastMessage(text: "Added \(added) shared to Folio", systemImage: "square.and.arrow.down")) }
            }
        }
        .focusedSceneValue(\.folioCommands, FolioCommandHandler(perform: perform))
        .onOpenURL { url in
            guard let route = FolioRoute(url: url) else { return }
            if calendar == nil { pendingRoute = route } else { open(route) }
        }
        .sheet(item: $requester.pending) { request in
            ComposerRoute(request: request, calendar: selection == .calendar ? calendar : nil)
                .environment(toasts)
        }
        .task {
            guard calendar == nil else { return }
            if let draft = store.drafts.load(), !draft.isEmpty { launchDraft = draft }
            let model = CalendarModel(today: store.today)
            #if DEBUG
            DebugLaunchOptions.apply(to: model, store: store)
            openDebugScreen(calendar: model)
            #endif
            calendar = model
            if let pendingRoute {
                self.pendingRoute = nil
                open(pendingRoute)
            }
            #if DEBUG
            if PerfDriver.isEnabled {
                await PerfDriver.run(calendar: model, requester: requester) { selection = $0 }
            }
            #endif
        }
    }

    /// Batch P: people who used Folio before the new looks see them once, after the greeting,
    /// never during the tour. (DEBUG shows it only with `-FolioDesignIntro YES`, so UI tests
    /// aren't interrupted.)
    private func offerDesignIntro() async {
        guard !DesignUsage().introSeen else { return }
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "FolioDesignIntro") else { return }
        #endif
        try? await Task.sleep(for: .seconds(2.2))
        guard tour?.isRunning != true, requester.pending == nil, !DesignUsage().introSeen else { return }
        showsDesignIntro = true
    }

    /// Classic and Daylight share the month-and-panel calendar (Daylight restyles it through
    /// the environment); Atlas has its own photo-first home (Batch P).
    @ViewBuilder private func calendarHome(_ calendar: CalendarModel) -> some View {
        if design == .atlas {
            AtlasCalendarScreen(model: calendar)
        } else {
            CalendarScreen(model: calendar)
        }
    }

    /// A design switch keeps the tab you're on when it still exists; Atlas opens Journal on
    /// its month albums, the others on the timeline.
    private func adapt(to design: AppDesign) {
        // Switched from Classic's Profile tab: carry on in the Profile sheet, on Design.
        if selection == .profile, !design.tabs.contains(.profile) {
            profileStartPage = .design
            showsProfile = true
        }
        if !design.tabs.contains(selection) { selection = .calendar }
        if designGuide.design != design { designGuide.finish() }
        guidePending = DesignGuideModel.allowed && !DesignGuideModel.hasSeen(design)
            && !DesignGuideStep.steps(for: design).isEmpty ? design : nil
        if design == .atlas {
            if journal.mode == .timeline { journal.mode = .months }
        } else {
            if journal.mode == .months { journal.mode = .timeline }
            calendar?.openDay = nil
        }
        // A new design opens on the whole month, not the week a collapsed calendar left behind.
        calendar?.expandRequests += 1
    }

    /// What decides whether the design guide may start: nothing else in front of it.
    private var guideMoment: String {
        let busy = [showsProfile, showsAddChooser, showsDesignIntro, showsDesignFeedback, requester.pending != nil,
                    tour?.isRunning == true, guideHold, scenePhase != .active]
        return (guidePending?.rawValue ?? "-") + busy.map { $0 ? "1" : "0" }.joined()
    }

    /// Starts the guide once a switch has settled — Profile closed, no page, sheet or tour — on
    /// the calendar, where its controls are.
    private func startDesignGuide() async {
        guard let pending = guidePending, pending == design, !guideMoment.dropFirst(pending.rawValue.count).contains("1")
        else { return }
        try? await Task.sleep(for: .milliseconds(600))
        guard !Task.isCancelled else { return }
        selection = .calendar
        calendar?.openDay = nil
        // The guide's first step is the whole month.
        calendar?.expandRequests += 1
        try? await Task.sleep(for: .milliseconds(450))
        guard !Task.isCancelled, guidePending == pending else { return }
        guidePending = nil
        // Atlas's one-time "each square is a day" tip says what the guide says.
        if pending == .atlas { UserDefaults.standard.set(true, forKey: "atlasTipDismissed") }
        designGuide.start(pending)
    }

    #if DEBUG
    private func openDebugScreen(calendar: CalendarModel) {
        if let tab = DebugLaunchOptions.tab { selection = tab }
        let firstEntry = store.entries(on: calendar.selectedDay).first { !$0.orderedPhotos.isEmpty }
            ?? store.entries(on: calendar.selectedDay).first
        switch DebugLaunchOptions.string("FolioOpen") {
        case "composer": requester.send(.entry(calendar.selectedDay))
        case "composerLarge": if let firstEntry { requester.send(.editEntry(firstEntry.id)) }
        case "taskComposer": requester.send(.task(calendar.selectedDay))
        case "scan": requester.send(.scan)
        case "entry": if let firstEntry { calendar.path = [firstEntry.id] }
        case "day": calendar.openDay = calendar.selectedDay
        default: break
        }
    }
    #endif

    /// Archive tiles and the tour replay land on a tab's root, already filtered.
    private func route(to destination: TabRouter.Destination) {
        router.pending = nil
        switch destination {
        case .entries, .photos:
            journal.path = []
            journal.showsTrash = false
            journal.filter = []
            journal.mode = destination == .photos ? .photos : .timeline
            selection = .journal
        case .daysWrittenOn:
            calendar?.path = []
            selection = .calendar
        case .tasksDone:
            UserDefaults.standard.set(true, forKey: PreferenceKeys.todoCompletedExpanded)
            selection = .todo
        case .day(let day):
            calendar?.path = []
            calendar?.jump(to: day.monthKey, selecting: day)
            // Atlas opens the day itself, full screen (Batch P).
            if design == .atlas { calendar?.openDay = day }
            selection = .calendar
        case .todo:
            selection = .todo
        case .month(let month):
            calendar?.path = []
            calendar?.openDay = nil
            calendar?.jump(to: month)
            selection = .calendar
        }
    }

    /// Widgets, controls and shortcuts (Batch J). Navigation only; Lock Folio covers it.
    private func open(_ link: FolioRoute) {
        let today = store.today
        switch link {
        case .newEntry: present(.entry(today))
        case .dictate: present(.dictation(today))
        case .newTask:
            selection = .todo
            present(.task(today))
        case .today, .onThisDay:
            requester.pending = nil
            // The day panel's On this day card sits at its top.
            route(to: .day(today))
        case .day(let raw):
            requester.pending = nil
            if let day = DayKey(rawValue: raw) { route(to: .day(day)) }
        case .task:
            requester.pending = nil
            selection = .todo
        case .search:
            requester.pending = nil
            calendar?.path = []
            selection = .calendar
            calendar?.showsSearch = true
        }
    }

    /// Keyboard shortcuts (Batch L): the same paths as the "+" button, tabs and the calendar header.
    private func perform(_ command: FolioCommand) {
        switch command {
        case .newEntry: present(.entry(selection == .calendar ? calendar?.selectedDay ?? store.today : store.today))
        case .newTask: open(.newTask)
        case .search: open(.search)
        case .today: open(.today)
        case .previousMonth, .nextMonth:
            selection = .calendar
            calendar?.page(by: command == .nextMonth ? 1 : -1, reduceMotion: UIAccessibility.isReduceMotionEnabled)
        case .tab(let tab):
            if tab == .profile, !design.hasProfileTab { showsProfile = true; return }
            guard design.tabs.contains(tab) else { return }
            requester.pending = nil
            selection = tab
        }
    }

    /// iPhone: Folio's own tab bar wherever the width is compact.
    private var usesFolioBar: Bool { sizeClass != .regular }

    /// The bar sits where the system bar was (now invisible underneath), so every tab's content
    /// already keeps clear of it; the keyboard simply covers it, as it covered the system bar.
    private var folioTabBar: some View {
        GeometryReader { proxy in
            FolioTabBar(tabs: design.tabs, selection: tabSelection) { tabSelection.wrappedValue = .add }
                .padding(.bottom, FolioTabBar.bottomGap(safeBottom: proxy.safeAreaInsets.bottom))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .ignoresSafeArea(edges: .bottom)
        }
        .ignoresSafeArea(.keyboard)
    }

    /// The tab bar's selection: choosing "+" opens the Add sheet instead of a tab. (During the
    /// tour "+" goes straight to a new page, as the tour's card says.)
    private var tabSelection: Binding<AppTab> {
        Binding {
            selection
        } set: { tab in
            guard tab == .add else { selection = tab; return }
            if tour?.isRunning == true {
                present(.entry(addDay))
            } else {
                showsAddChooser = true
            }
        }
    }

    /// The day "+" adds to: the selected day on the calendar, today elsewhere.
    private var addDay: DayKey {
        selection == .calendar ? calendar?.selectedDay ?? store.today : store.today
    }

    private func presentChosenAdd() {
        guard let chosenAdd else { return }
        self.chosenAdd = nil
        present(chosenAdd)
    }

    private func present(_ request: NewItemRequest) {
        // "+" offers the same draft itself; the pill isn't needed once a composer opens.
        launchDraft = nil
        requester.send(request)
    }

    private func discardLaunchDraft() {
        store.drafts.clear()
        launchDraft = nil
        toasts.show(ToastMessage(text: "Draft discarded", systemImage: "trash"))
    }

    /// Lets the tour move between tabs and open or close the composer (SPEC §6.15).
    private func connectTour() {
        tour?.navigator = TourNavigator(
            selectedTab: { selection },
            select: { tab in
                calendar?.path = []
                calendar?.openDay = nil
                selection = design.tabs.contains(tab) ? tab : .calendar
            },
            isComposerOpen: { requester.pending != nil },
            openComposer: {
                calendar?.path = []
                requester.send(.entry(calendar?.selectedDay ?? store.today))
            },
            closeComposer: { requester.pending = nil }
        )
    }
}

#if DEBUG
#Preview("Light") {
    MainTabView()
        .environment(PreviewData.previewStore())
}

#Preview("Dark") {
    MainTabView()
        .environment(PreviewData.previewStore())
        .preferredColorScheme(.dark)
}
#endif

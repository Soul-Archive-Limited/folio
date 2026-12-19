import Combine
import DeclaredAgeRange
import SwiftUI

/// The window root: onboarding on first launch, then the app, the greeting on cold launch,
/// the guided tour after onboarding, and the privacy cover.
struct AppRootView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(DiaryStore.self) private var store
    @Environment(AccountModel.self) private var account
    @Environment(SyncEngine.self) private var sync
    @Environment(CalendarEvents.self) private var calendarEvents
    @Environment(\.requestAgeRange) private var requestAgeRange
    @AppStorage(PreferenceKeys.hasOnboarded) private var hasOnboarded = false
    /// Classic, Daylight or Atlas (Batch P), synced with the account; every design shows the same diary.
    @AppStorage(AppDesign.key) private var design: AppDesign = .classic
    @State private var greeting: GreetingIntroModel?
    @State private var tour = TourModel()
    @State private var startsTourAfterGreeting = false
    /// Lock Folio (Batch J): its own window over every scene.
    @State private var lock = AppLock.shared

    /// Changes whenever the theme colour does (a ready-made one, or a new colour-wheel pick).
    private var themeKey: String { ThemeStore.shared.choice.rawValue + ThemeStore.shared.custom.hex }

    var body: some View {
        ZStack {
            if hasOnboarded {
                content
            } else {
                OnboardingView(onFinish: finishOnboarding)
                    .transition(.opacity)
            }
            if let greeting {
                GreetingIntroView(model: greeting, onFinish: greetingFinished)
                    .zIndex(1)
            }
        }
        .environment(tour)
        .environment(\.appDesign, design)
        .environment(\.designGuideHold, greeting != nil)
        // System controls (toggles, links, pickers) follow the theme colour too (December 2026).
        .tint(Color.accentText)
        .onChange(of: themeKey, initial: true) { WindowAppearance.applyTint() }
        .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)) { _ in store.lookChanged() }
        .onChange(of: store.settings().appearance, initial: true) { _, _ in
            applyAppearance()
            SystemSettingsBridge().reconcile(with: store)
        }
        // Atlas is drawn for the dark; switching away hands Theme back (Batch P).
        .onChange(of: design) { applyAppearance() }
        .onChange(of: store.settings().writingFont) { SystemSettingsBridge().reconcile(with: store) }
        .onChange(of: store.settings().firstWeekday) { SystemSettingsBridge().reconcile(with: store) }
        .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)) { _ in
            SystemSettingsBridge().reconcile(with: store)
        }
        .privacyCovered()
        // Cold launch with the lock on: draw the launch screen until the lock window is up.
        .overlay {
            if lock.hidesContent {
                ZStack { Color.bg; AppMark() }.ignoresSafeArea()
            }
        }
        .onChange(of: store.settings().displayName, initial: true) { _, name in lock.displayName = name }
        .onAppear { lock.attachScenes() }
        .onChange(of: scenePhase) { old, phase in
            // Every cover (root and sheets) reads the same stored line, so it's picked here, once.
            if old == .active { PrivacyCoverLines.advance() }
            if phase == .background {
                CrashLoopGuard.sessionEndedCleanly()
                UserDefaults.standard.set(AppClock.now, forKey: PreferenceKeys.lastBackgroundAt)
                TrashMaintenance.scheduleRefresh(signedIn: account.isSignedIn, changesWaiting: account.isSignedIn && !sync.isUpToDate)
                sync.enterBackground()
                lock.didEnterBackground()
                WidgetSnapshotWriter.shared.writeNow()
            }
            // Launch reaches `.active` too, so this covers launch and every foreground.
            if phase == .active {
                CrashLoopGuard.sessionActive()
                lock.didBecomeActive()
                // Theme, writing font or first weekday may have changed in the Settings app.
                SystemSettingsBridge().reconcile(with: store)
                applyAppearance()
                TrashMaintenance.purgeIfPossible(store)
                ReminderScheduler.shared.reschedule()
                WidgetSnapshotWriter.shared.applyPendingTicks()
                sync.enterForeground()
            }
        }
        .task {
            prepareGreetingIfNeeded()
            // A tour left half-way resumes once the greeting is out of the way.
            if hasOnboarded, greeting == nil { tour.resumeIfNeeded() }
        }
        .task(priority: .utility) { await store.backfillDisplayRenditions() }
        // Reminders: each device schedules its own from the synced tasks (Batch I).
        .task { ReminderScheduler.shared.start(store: store) }
        .onChange(of: store.revision) {
            ReminderScheduler.shared.reschedule()
            WidgetSnapshotWriter.shared.scheduleWrite()
            OnThisDayNotifier.shared.reschedule()
        }
        .task { OnThisDayNotifier.shared.start(store: store) }
        #if DEBUG
        .task { calendarEvents.seedForScreenshots() }
        .task { SyncProbe.start(store: store, sync: sync) }
        #endif
        // Widgets (Batch J): ticks made on a widget, then a fresh snapshot.
        .task { WidgetSnapshotWriter.shared.start(store: store) }
        .task { await account.checkAppleCredential() }
        // Batch M: is Apple's age check required here? Asked once at launch (≤ 3 s), ready for sign-in.
        .task(priority: .utility) { _ = await AgeAssurance.requirement.value }
        // Batch M: where the law requires it, people signed in before the age check get it once.
        .task(id: account.userID) { await account.checkAgeIfRequired(with: requestAgeRange) }
    }

    @ViewBuilder private var content: some View {
        #if DEBUG
        switch DebugLaunchOptions.screen {
        case .gallery: DesignGalleryView()
        case .cover: PrivacyCoverView(name: store.settings().displayName)
        case .greeting, nil: MainTabView()
        }
        #else
        MainTabView()
        #endif
    }

    /// Theme on every window; Atlas always dark (Batch P).
    private func applyAppearance() {
        let preference = AppearancePreference(rawValue: store.settings().appearance) ?? .system
        WindowAppearance.apply(design.forcesDark ? .dark : preference)
    }

    /// SPEC §6.1 step 8: onboarding → greeting → tour.
    private func finishOnboarding() {
        // The design was chosen during onboarding, so the "new looks" sheet isn't needed (Batch P).
        DesignUsage().markIntroSeen(now: AppClock.now)
        // …and the tour teaches the design they picked, so its own guide never shows on top.
        let picked = UserDefaults.standard.string(forKey: AppDesign.key).flatMap(AppDesign.init(rawValue:)) ?? .classic
        DesignGuideModel.markSeen(picked)
        withAnimation(FolioMotion.standard()) { hasOnboarded = true }
        startsTourAfterGreeting = true
        greeting = GreetingFactory(defaults: .standard)
            .makeIfNeeded(now: AppClock.now, name: store.settings().displayName, summary: store.greetingSummary(), force: true)
        if greeting == nil { tour.start() }
    }

    private func greetingFinished() {
        greeting = nil
        if startsTourAfterGreeting {
            startsTourAfterGreeting = false
            tour.start()
        } else {
            tour.resumeIfNeeded()
        }
    }

    private func prepareGreetingIfNeeded() {
        // With the lock on, the lock screen is the greeting.
        guard greeting == nil, hasOnboarded, lock.state == .open else { return }
        let factory = GreetingFactory(defaults: .standard)
        #if DEBUG
        if let screen = DebugLaunchOptions.screen, screen != .greeting { return }
        if DebugLaunchOptions.skipsGreeting { return }
        let force = DebugLaunchOptions.screen == .greeting
        #else
        let force = false
        #endif
        greeting = factory.makeIfNeeded(now: AppClock.now, name: store.settings().displayName,
                                        summary: store.greetingSummary(), force: force)
        #if DEBUG
        greeting?.holdsBeforeDissolve = DebugLaunchOptions.holdsGreeting
        #endif
    }
}

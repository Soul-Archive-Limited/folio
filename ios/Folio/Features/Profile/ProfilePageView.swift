import StoreKit
import SwiftUI

/// One Profile page (Batch N). Each is an inset-grouped list of the sections that used to sit
/// on one long Profile screen.
struct ProfilePageView: View {
    let page: ProfilePage
    @Environment(DiaryStore.self) private var store

    var body: some View {
        Group {
            switch page {
            case .account: ProfileAccountPage()
            case .categories: CategoriesManagerView()
            case .design: DesignSettingsView()
            case .appearance:
                ProfileList {
                    ProfileThemeColorSection()
                    ProfileAppearanceSection()
                }
            case .writing: ProfileList { ProfileWritingSection(); ProfileIntelligenceSection() }
            case .todo: ProfileList { ProfileTodoSection() }
            case .notifications:
                ProfileList {
                    ProfileMemoriesSection()
                    if store.showsTodo { ProfileTaskRemindersSection() }
                    ProfileCalendarSection()
                }
            case .widgets: ProfileList { ProfileWidgetsSection() }
            case .privacy: ProfileList { ProfilePrivacySection() }
            case .data: ProfileDataPage()
            case .help: ProfileHelpPage()
            }
        }
        .navigationTitle(page.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Account & Sync: sign-in for a guest; the account, sync, devices, the owner's invites,
/// recovery key, linking, sign out and delete for someone signed in.
struct ProfileAccountPage: View {
    @Environment(AccountModel.self) private var account
    @State private var routes = AccountRoutes()

    var body: some View {
        ProfileList {
            ProfileAccountSection(routes: routes)
        }
        .animation(FolioMotion.standard(), value: account.isSignedIn)
        .modifier(AccountPresentations(routes: routes))
    }
}

/// Your data: Recently Deleted (pushed), export, PDF and erase.
struct ProfileDataPage: View {
    @Environment(ProfileNavigation.self) private var navigation
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var showsRecentlyDeleted = false

    var body: some View {
        ProfileList {
            ProfileDataSection(showsRecentlyDeleted: $showsRecentlyDeleted)
        }
        .onChange(of: showsRecentlyDeleted) { _, shows in
            guard shows else { return }
            showsRecentlyDeleted = false
            navigation.push(.recentlyDeleted, regular: sizeClass == .regular)
        }
    }
}

/// The To-do page on or off (owner request, December 2026). Off only hides it.
struct ProfileTodoSection: View {
    @AppStorage(TodoSetting.key) private var showsTodo = true

    var body: some View {
        Section {
            Toggle(isOn: $showsTodo) {
                ProfileRowLabel(title: "Show To-do", image: "folio.todo")
            }
            .accessibilityIdentifier("profile.showsTodo")
        } footer: {
            Text(showsTodo
                 ? "Turn this off to keep Folio to your diary. It hides the To-do page and every task, and never deletes them."
                 : "To-do is hidden, and its reminders are paused. Every task is still saved and comes back when you turn this on.")
        }
    }
}

/// Task reminders (Batch N): where notifications stand, since reminders are set per task.
struct ProfileTaskRemindersSection: View {
    @State private var access: ReminderScheduler.Access?
    @Environment(\.openURL) private var openURL

    var body: some View {
        Section {
            ProfileRowLabel(title: "Task reminders", systemImage: "bell", detail: detail)
                .task { access = await ReminderScheduler.shared.access() }
            if access == .denied {
                Button {
                    if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
                } label: {
                    ProfileRowLabel(title: "Open Settings", systemImage: "gear", accessory: .external)
                }
            }
        } header: {
            Text("Reminders")
        } footer: {
            Text("Turn on Remind me in a task to get a reminder. Reminders are set on each device, in its own time zone; nothing goes through a server.")
        }
    }

    private var detail: String {
        switch access {
        case .granted: String(localized: "On")
        case .denied: String(localized: "Off in Settings")
        default: String(localized: "Asks when you first set one")
        }
    }
}

/// Help & About: the tour, the marks key, support, legal pages, company details and version.
struct ProfileHelpPage: View {
    @Environment(TourModel.self) private var tour: TourModel?
    @Environment(\.tabRouter) private var router
    @Environment(\.requestReview) private var requestReview
    @State private var showsMarkersKey = false

    var body: some View {
        ProfileList {
            Section("Help") {
                Button {
                    router?.open(.daysWrittenOn)
                    tour?.replay()
                } label: {
                    ProfileRowLabel(title: "Show the tour again", systemImage: "sparkles.rectangle.stack")
                }
                Button { showsMarkersKey = true } label: {
                    ProfileRowLabel(title: "What do the marks mean?", systemImage: "circle.grid.3x3")
                }
                Link(destination: Self.url("support")) {
                    ProfileRowLabel(title: "Support & FAQ", systemImage: "questionmark.circle", accessory: .external)
                }
                Link(destination: URL(string: "mailto:support@devilsense.com")!) {
                    ProfileRowLabel(title: "Contact support", systemImage: "envelope", accessory: .external)
                }
            }

            Section("Legal") {
                Link(destination: Self.url("privacy")) {
                    ProfileRowLabel(title: "Privacy Policy", systemImage: "hand.raised", accessory: .external)
                }
                Link(destination: Self.url("terms")) {
                    ProfileRowLabel(title: "Terms of Use", systemImage: "doc.text", accessory: .external)
                }
                Link(destination: Self.url("acceptable-use")) {
                    ProfileRowLabel(title: "Acceptable use", systemImage: "checkmark.shield", accessory: .external)
                }
                Link(destination: Self.url("accessibility")) {
                    ProfileRowLabel(title: "Accessibility", systemImage: "accessibility", accessory: .external)
                }
                Link(destination: Self.url("imprint")) {
                    ProfileRowLabel(title: "Company details", systemImage: "building.2", accessory: .external)
                }
                Link(destination: Self.url("open-source")) {
                    ProfileRowLabel(title: "Open source licences", systemImage: "shippingbox", accessory: .external)
                }
                Link(destination: URL(string: "https://github.com/Soul-Archive-Limited/folio")!) {
                    ProfileRowLabel(title: "Source code on GitHub", systemImage: "chevron.left.forwardslash.chevron.right", accessory: .external)
                }
            }

            Section {
                Link(destination: URL(string: "https://folio.devilsense.com")!) {
                    ProfileRowLabel(title: "Website", systemImage: "globe", accessory: .external)
                }
                // The only place Folio asks for a rating (SPEC §6.9).
                Button { requestReview() } label: {
                    ProfileRowLabel(title: "Rate Folio", systemImage: "star")
                }
                ProfileRowLabel(title: "Version", systemImage: "info.circle", detail: Self.version)
            } header: {
                Text("About")
            } footer: {
                Text("Made by Soul Archive Ltd · registered in England and Wales, no. 16186654\n© 2026 Soul Archive Ltd")
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.top, Spacing.s)
            }

            #if DEBUG
            ProfileDeveloperSection()
            #endif
        }
        .sheet(isPresented: $showsMarkersKey) { MarkersKeyView() }
    }

    static func url(_ path: String) -> URL {
        URL(string: "https://folio.devilsense.com/\(path)")!
    }

    static var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "\(short) (\(build))"
    }
}

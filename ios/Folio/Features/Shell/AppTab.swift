import SwiftUI

/// The main tabs (SPEC §2). Tonight is the evening check-in that Daylight and Atlas add
/// (Batch P); Classic shows the other four (`AppDesign.tabs`).
enum AppTab: Hashable, CaseIterable {
    case calendar, journal, todo, tonight, profile
    /// Daylight and Atlas: the "+" circle beside the tab bar (Batch P polish). It's never the
    /// selected tab — choosing it opens the Add sheet and the tab bar stays where it was.
    case add

    /// Journal and To-do minimise the tab bar on scroll (SPEC §2).
    var minimisesTabBar: Bool { self == .journal || self == .todo }

    /// The tab's name, as the tab bar and VoiceOver say it.
    var title: LocalizedStringResource {
        switch self {
        case .calendar: "Calendar"
        case .journal: "Journal"
        case .todo: "To-do"
        case .tonight: "Tonight"
        case .profile: "Profile"
        case .add: "Add"
        }
    }

    /// The tab's icon: Folio's own symbols, and the system moon for Tonight.
    var icon: Image {
        switch self {
        case .calendar: Image("folio.calendar")
        case .journal: Image("folio.journal")
        case .todo: Image("folio.todo")
        case .tonight: Image(systemName: "moon.stars")
        case .profile: Image("folio.profile")
        case .add: Image(systemName: "plus")
        }
    }
}

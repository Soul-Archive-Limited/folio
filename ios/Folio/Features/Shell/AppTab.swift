import Foundation

/// The main tabs (SPEC §2). Tonight is the evening check-in that Daylight and Atlas add
/// (Batch P); Classic shows the other four (`AppDesign.tabs`).
enum AppTab: Hashable, CaseIterable {
    case calendar, journal, todo, tonight, profile

    /// The floating "+" appears on these tabs.
    var showsAddButton: Bool { self != .profile && self != .tonight }

    /// Journal and To-do minimise the tab bar on scroll (SPEC §2).
    var minimisesTabBar: Bool { self == .journal || self == .todo }
}

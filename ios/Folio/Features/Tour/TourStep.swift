import SwiftUI

/// The guided tour's six steps (SPEC §6.15), in order; To-do is left out while it's turned off. Look-only steps move on by themselves
/// after a few seconds; action steps move on when the user does the thing (or taps Next).
enum TourStep: Int, CaseIterable, Identifiable, Sendable {
    case month = 1, tapDay, add, composerTools, todo, profile

    var id: Int { rawValue }

    /// Which surface draws the card: the main tab view, or the composer sheet above it.
    enum Host { case main, composer }

    var host: Host { self == .composerTools ? .composer : .main }

    /// Look-only steps advance after `TourModel.autoAdvanceDelay`; action steps wait.
    var isLookOnly: Bool { self != .tapDay && self != .add && self != .profile }

    var tab: AppTab {
        switch self {
        case .month, .tapDay, .add, .composerTools: .calendar
        case .todo: .todo
        case .profile: .profile
        }
    }

    var title: LocalizedStringKey {
        switch self {
        case .month: "Your month"
        case .tapDay: "Tap a day"
        case .add: "Write your first page"
        case .composerTools: "Photos, mood, places, your voice"
        case .todo: "To-do"
        case .profile: "Make it yours"
        }
    }

    func message(showsTodo: Bool) -> LocalizedStringKey {
        switch self {
        case .month: "Days you write on get a photo or a dot."
        case .tapDay: showsTodo ? "Tap a day to see its pages and tasks." : "Tap a day to see its pages."
        case .add: "Tap + to write. The calendar stays above while you type."
        case .composerTools: "Add photos, a category, how the day felt (the smiling face) or a place — or dictate instead of typing."
        case .todo: "Tasks you finish stay on their day, ticked."
        case .profile: "Make categories with your own colours. Turn on sync any time."
        }
    }
}

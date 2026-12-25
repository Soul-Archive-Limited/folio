import SwiftUI

/// The three looks Folio can wear (Batch P, SPEC §6.23). Only how the diary is shown changes:
/// every design reads and writes the same on-device store, so pages, tasks, photos, moods,
/// places and categories are the same in all three, and sync carries on underneath.
/// Kept in `@AppStorage` and synced with the account (`LookSettings`), so the web and other
/// devices show the same design.
enum AppDesign: String, CaseIterable, Identifiable, Sendable {
    case classic, daylight, atlas

    nonisolated static let key = "appDesign"

    var id: Self { self }

    var title: LocalizedStringKey {
        switch self {
        case .classic: "Classic"
        case .daylight: "Daylight"
        case .atlas: "Atlas"
        }
    }

    var name: String {
        switch self {
        case .classic: String(localized: "Classic")
        case .daylight: String(localized: "Daylight")
        case .atlas: String(localized: "Atlas")
        }
    }

    /// One line on what it is.
    var tagline: LocalizedStringKey {
        switch self {
        case .classic: "The original Folio: a calm month, glass and a soft aura."
        case .daylight: "Your day, planned and kept. The calendar comes first."
        case .atlas: "Your year in photographs. Memories come first."
        }
    }

    /// Who will like it, by what matters most to them.
    var goodFor: LocalizedStringKey {
        switch self {
        case .classic: "Good if you mostly write: a calm month, your pages under each day, and nothing extra. Already using Folio? Nothing moves."
        case .daylight: "Good if you plan your days: pages, to-dos and Apple Calendar events for each day sit together under the month, with an evening check-in."
        case .atlas: "Good if you mostly look back: every day becomes a photo, each month a cover, and a day opens full screen like an album page."
        }
    }

    /// Short points shown under the description, each with its symbol.
    var features: [DesignFeature] {
        switch self {
        case .classic: [
            .init(symbol: "square.grid.3x3.fill", text: "Month grid with photo tiles"),
            .init(symbol: "circle.lefthalf.filled", text: "Light, dark or match iPhone"),
            .init(symbol: "pin.fill", text: "The original Folio, everything where it was"),
        ]
        case .daylight: [
            .init(symbol: "circle.grid.3x3.fill", text: "Round photo days"),
            .init(symbol: "rectangle.stack.fill", text: "Journal, To-do and Calendar for each day"),
            .init(symbol: "checklist", text: "Add a to-do right under the day"),
            .init(symbol: "moon.stars.fill", text: "Tonight: mood and one line"),
        ]
        case .atlas: [
            .init(symbol: "photo.fill", text: "A photo cover for every month"),
            .init(symbol: "arrow.up.left.and.arrow.down.right", text: "Days open full screen"),
            .init(symbol: "photo.stack.fill", text: "Months as photo albums"),
            .init(symbol: "moon.stars.fill", text: "Tonight: mood and one line"),
        ]
        }
    }

    var symbol: String {
        switch self {
        case .classic: "square.grid.3x3"
        case .daylight: "sun.horizon"
        case .atlas: "photo.stack"
        }
    }

    /// Atlas is drawn for the dark: its photos sit on near-black. The others follow Theme.
    var forcesDark: Bool { self == .atlas }

    /// Daylight and Atlas add the evening check-in as a tab of its own.
    var hasTonightTab: Bool { self != .classic }

    /// The plain page colour under each design's background, for fades that must match it.
    var pageColor: Color {
        switch self {
        case .classic: .bg
        case .daylight: .daylightBase
        case .atlas: .atlasBase
        }
    }

    /// Classic keeps Profile as a tab; Daylight and Atlas open it from the calendar's header.
    /// Every design puts "+" in its own circle beside the tab bar (owner review, December 2026:
    /// Classic's floating "+" above the bar was the odd one out).
    var hasProfileTab: Bool { self == .classic }

    /// The tabs in order, as the tab bar shows them (the tour measures them by index). To-do is
    /// left out while it's turned off (`TodoSetting`).
    var tabs: [AppTab] { tabs(showsTodo: TodoSetting.isOn()) }

    func tabs(showsTodo: Bool) -> [AppTab] {
        // Daylight and Atlas: Tonight takes Profile's place, which opens from the calendar (Batch P polish).
        let tabs: [AppTab] = [.calendar, .journal, .todo, hasTonightTab ? .tonight : .profile]
        return showsTodo ? tabs : tabs.filter { $0 != .todo }
    }

    /// The design picked on this device; Classic until someone chooses.
    static var current: AppDesign {
        UserDefaults.standard.string(forKey: key).flatMap(AppDesign.init(rawValue:)) ?? .classic
    }
}

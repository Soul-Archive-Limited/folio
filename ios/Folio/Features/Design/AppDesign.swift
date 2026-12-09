import SwiftUI

/// The three looks Folio can wear (Batch P, SPEC §6.23). Only how the diary is shown changes:
/// every design reads and writes the same on-device store, so pages, tasks, photos, moods,
/// places and categories are the same in all three, and sync carries on underneath.
/// Device-only (`@AppStorage`), never synced: trying a design on one iPhone changes nothing
/// on the web or on another device.
enum AppDesign: String, CaseIterable, Identifiable, Sendable {
    case classic, daylight, atlas

    static let key = "appDesign"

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

    /// Short points shown under the description.
    var highlights: [LocalizedStringKey] {
        switch self {
        case .classic: ["Month grid with photo tiles", "Light, dark or match iPhone", "The original Folio, everything where it was"]
        case .daylight: ["Round photo days", "Journal, To-do and Calendar for each day", "Add a to-do right under the day", "Tonight: mood and one line"]
        case .atlas: ["A photo cover for every month", "Days open full screen", "Months as photo albums", "Tonight: mood and one line"]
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

    /// The tabs in order, as the tab bar shows them (the tour measures them by index).
    var tabs: [AppTab] {
        hasTonightTab ? [.calendar, .journal, .todo, .tonight, .profile] : [.calendar, .journal, .todo, .profile]
    }

    /// The design picked on this device; Classic until someone chooses.
    static var current: AppDesign {
        UserDefaults.standard.string(forKey: key).flatMap(AppDesign.init(rawValue:)) ?? .classic
    }
}

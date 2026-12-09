import Foundation

/// One stop of the design guide (Batch P polish): the short walkthrough shown once, the first
/// time someone switches to Daylight or Atlas. Each stop rings a real control on screen.
enum DesignGuideStep: String, CaseIterable, Identifiable, Sendable {
    case cover, month, day, add, tonight, profile

    var id: String { rawValue }

    /// The stops for a design, in order. Classic has no guide: it's the Folio people know.
    static func steps(for design: AppDesign) -> [DesignGuideStep] {
        switch design {
        case .classic: []
        case .daylight: [.month, .day, .add, .tonight, .profile]
        case .atlas: [.cover, .month, .add, .tonight, .profile]
        }
    }

    func title(in design: AppDesign) -> LocalizedStringResource {
        switch self {
        case .cover: "Every month has a cover"
        case .month: design == .atlas ? "A contact sheet of days" : "Your month at a glance"
        case .day: "Everything for one day"
        case .add: "One + for everything"
        case .tonight: "Tonight"
        case .profile: "Profile and designs"
        }
    }

    func message(in design: AppDesign) -> LocalizedStringResource {
        switch self {
        case .cover:
            "Your latest photo of the month. Swipe or use ‹ › to change month, and tap the year to jump."
        case .month:
            design == .atlas
                ? "Each square is a day. Tap one to open it full screen, with its pages and to-dos."
                : "A photo means you wrote that day. The dots under a day are pages, to-dos and events."
        case .day:
            "Tap any day: its pages, to-dos and events open here. Add a to-do right in the list."
        case .add:
            "Write a page, add a to-do, speak, or scan a paper page — for the day you've picked."
        case .tonight:
            design == .atlas
                ? "Which day of the year it is, how today felt, and one line about it."
                : "Once a day: pick how it felt and add a line. Open to-dos can move to tomorrow."
        case .profile:
            design == .atlas
                ? "Settings, categories and sync. Switch to Classic or Daylight any time under Design."
                : "Settings, categories and sync. Switch to Classic or Atlas any time under Design."
        }
    }
}

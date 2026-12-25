import SwiftUI

/// How a day felt, on five steps (Batch J). Optional on every entry. Shown as
/// Folio's own drawn faces (`MoodGlyph`), never the system's emoji.
nonisolated enum Mood: Int, CaseIterable, Identifiable, Sendable {
    case heavy = 1, low, steady, good, bright

    var id: Int { rawValue }

    var title: String {
        switch self {
        // Batch O (owner): plain words everyone reads the same way (were Heavy · Low · Steady ·
        // Good · Bright). The stored values 1…5 don't change.
        case .heavy: String(localized: "Rough")
        case .low: String(localized: "Low")
        case .steady: String(localized: "Okay")
        case .good: String(localized: "Good")
        case .bright: String(localized: "Great")
        }
    }

    /// Cool to warm through a sandy middle, so neighbouring steps read apart in the faces and in
    /// Year in Pixels. Their own tokens (`moods`), not the accent, shared with the web.
    @MainActor var color: Color {
        switch self {
        case .heavy: .moodRough
        case .low: .moodLow
        case .steady: .moodOkay
        case .good: .moodGood
        case .bright: .moodGreat
        }
    }
}

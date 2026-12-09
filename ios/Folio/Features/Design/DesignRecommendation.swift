import Foundation

/// Which design to suggest from onboarding's "What will you keep here?" answers (Batch P).
/// Plans and tasks point to Daylight, memories and travel to Atlas, old diaries and gratitude
/// to Classic. Nothing picked → no suggestion; a tie goes to the calendar-first Daylight.
enum DesignRecommendation {
    static func suggest(for uses: Set<OnboardingUse>) -> AppDesign? {
        guard !uses.isEmpty else { return nil }
        var score: [AppDesign: Int] = [.classic: 0, .daylight: 0, .atlas: 0]
        for use in uses {
            switch use {
            case .tasks: score[.daylight, default: 0] += 2
            case .work: score[.daylight, default: 0] += 1
            case .memories, .travel: score[.atlas, default: 0] += 2
            case .oldDiaries, .gratitude: score[.classic, default: 0] += 1
            }
        }
        let order: [AppDesign] = [.daylight, .atlas, .classic]
        let best = score.values.max() ?? 0
        return order.first { score[$0] == best }
    }

    /// Why it's suggested, in a few words.
    static func reason(for design: AppDesign) -> String {
        switch design {
        case .daylight: String(localized: "Suggested because you'll keep tasks and plans here.")
        case .atlas: String(localized: "Suggested because you'll keep memories and travel here.")
        case .classic: String(localized: "Suggested because you'll keep a written diary here.")
        }
    }
}

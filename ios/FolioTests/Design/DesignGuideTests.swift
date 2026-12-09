import Foundation
import Testing
@testable import Folio

@Suite("Design guide (Batch P polish)")
@MainActor
struct DesignGuideTests {
    private func freshDefaults() -> UserDefaults {
        let name = "DesignGuideTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    @Test("Daylight and Atlas have five stops each; Classic has none")
    func steps() {
        #expect(DesignGuideStep.steps(for: .classic).isEmpty)
        #expect(DesignGuideStep.steps(for: .daylight) == [.month, .day, .add, .tonight, .profile])
        #expect(DesignGuideStep.steps(for: .atlas) == [.cover, .month, .add, .tonight, .profile])
    }

    @Test("Seen is remembered per design")
    func seen() {
        let defaults = freshDefaults()
        #expect(!DesignGuideModel.hasSeen(.daylight, defaults: defaults))
        DesignGuideModel.markSeen(.daylight, defaults: defaults)
        DesignGuideModel.markSeen(.daylight, defaults: defaults)
        #expect(DesignGuideModel.hasSeen(.daylight, defaults: defaults))
        #expect(!DesignGuideModel.hasSeen(.atlas, defaults: defaults))
    }

    @Test("Next walks every stop, then the guide closes; Back stops at the first")
    func walk() {
        let guide = DesignGuideModel()
        guide.start(.atlas)
        #expect(guide.current == .cover)
        guide.back()
        #expect(guide.current == .cover)
        for _ in 0..<4 { guide.next() }
        #expect(guide.current == .profile && guide.isLast)
        guide.next()
        #expect(!guide.isRunning)
    }

    @Test("Classic never starts a guide")
    func classic() {
        let guide = DesignGuideModel()
        guide.start(.classic)
        #expect(!guide.isRunning)
    }
}

import Foundation
import Testing
@testable import Folio

/// iOS can start Folio in the background while the iPhone is locked (DECISIONS 364).
@MainActor
@Suite("Sealed diary")
struct SealedDiaryTests {
    @Test("Nothing opens while the iPhone is locked; the diary opens once it's unlocked")
    func opensAfterUnlock() {
        var locked = true
        let launcher = DiaryLauncher(isSealed: { locked })
        #expect(launcher.diary == nil)
        #expect(launcher.open() == nil, "no empty stand-in while it's locked")
        locked = false
        let first = launcher.open()
        #expect(first != nil)
        #expect(launcher.open()?.store === first?.store, "it opens once")
    }

    @Test("A file iOS won't let Folio read is sealed; a missing or readable one isn't")
    func sealedFile() throws {
        let url = URL.temporaryDirectory.appending(path: "sealed-\(UUID().uuidString)")
        #expect(!FolioPersistence.isSealed(at: url))
        try Data("diary".utf8).write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }
        #expect(!FolioPersistence.isSealed(at: url))
        try FileManager.default.setAttributes([.posixPermissions: 0], ofItemAtPath: url.path(percentEncoded: false))
        #expect(FolioPersistence.isSealed(at: url))
    }

    @Test("A count iOS couldn't make is zero, not the largest number there is")
    func countsWhileSealed() {
        #expect(DiaryStore.usableCount(NSNotFound) == 0)
        #expect(DiaryStore.usableCount(nil) == 0)
        #expect(DiaryStore.usableCount(3) == 3)
    }
}

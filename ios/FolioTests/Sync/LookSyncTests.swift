import FolioCrypto
import Foundation
import SwiftData
import Testing
@testable import Folio

/// Design, theme colour, season effect, celebrations and the to-do switch follow the account (18 Dec 2026).
/// They live in the app's `UserDefaults`, so each test puts back what was there.
@MainActor
@Suite("Sync: the look follows the account", .serialized)
struct LookSyncTests {
    let container: ModelContainer
    let store: DiaryStore
    let saved = LookSettings.current()
    static let pink = LookSettings(design: "atlas", themeColor: "custom", themeCustomColor: "E0407A",
                                   seasonEffect: "winter", celebrations: false, showsTodo: false)

    init() throws {
        LookSettings.remove()
        container = try FolioPersistence.makeContainer(inMemory: true)
        store = DiaryStore(context: container.mainContext)
    }

    private func restore() {
        LookSettings.remove()
        saved.apply()
        ThemeStore.shared.reload()
    }

    @Test("The look travels inside the settings record")
    func lookRoundTrips() throws {
        defer { restore() }
        Self.pink.apply()
        let payload = try store.payload(of: store.settings())
        let decoded = try RecordPayload.decoder.decode(RecordPayload.Settings.self, from: payload)
        #expect(decoded.look == Self.pink)
    }

    @Test("Settings from an older build, with no look, leave this device's look as it is")
    func olderSettingsKeepTheLook() throws {
        defer { restore() }
        Self.pink.apply()
        var older = try RecordPayload.decoder.decode(RecordPayload.Settings.self, from: store.payload(of: store.settings()))
        older.look = nil
        let remote = SyncWire.Remote(id: UserSettings.singletonID, type: RecordType.settings.rawValue, version: 1,
                                     ciphertext: "", nonce: "", clientUpdatedAt: Date.now.millisecondsSince1970 + 60_000, deleted: false)
        store.applyRemote(remote, type: .settings, plaintext: try RecordPayload.encoder.encode(older))
        #expect(LookSettings.current() == Self.pink)
    }

    @Test("A look chosen here is sent; a look that arrived from another device isn't sent back")
    func onlyLocalChangesAreSent() throws {
        defer { restore() }
        let settings = store.settings()
        settings.isDirty = false
        store.lookChanged()
        #expect(!settings.isDirty, "nothing changed")

        LookSettings(design: "daylight").apply()
        store.lookChanged()
        #expect(settings.isDirty, "a design picked on this iPhone goes to the account")

        settings.isDirty = false
        var arriving = try RecordPayload.decoder.decode(RecordPayload.Settings.self, from: store.payload(of: settings))
        arriving.look = Self.pink
        let remote = SyncWire.Remote(id: UserSettings.singletonID, type: RecordType.settings.rawValue, version: 2,
                                     ciphertext: "", nonce: "", clientUpdatedAt: Date.now.millisecondsSince1970 + 60_000, deleted: false)
        store.isApplyingRemote = true
        store.applyRemote(remote, type: .settings, plaintext: try RecordPayload.encoder.encode(arriving))
        store.lookChanged() // what the defaults-change notice does while the look is written in
        store.isApplyingRemote = false
        #expect(LookSettings.current() == Self.pink)
        #expect(ThemeStore.shared.choice == .custom)
        store.lookChanged()
        #expect(!settings.isDirty, "the arrived look isn't echoed back")
    }
}

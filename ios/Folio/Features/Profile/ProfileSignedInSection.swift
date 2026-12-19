import FolioCrypto
import SwiftUI

/// Signed in (SPEC §6.9): who, sync status and last synced, Sync now, Devices, Recovery key,
/// Link a browser or device, Sign out, Delete account.
/// The sheets themselves are presented by `ProfileView` (`AccountRoutes`).
struct ProfileSignedInSection: View {
    let routes: AccountRoutes

    @Environment(AccountModel.self) private var account
    @Environment(DiaryStore.self) private var store
    @Environment(SyncEngine.self) private var sync
    @Environment(ToastCenter.self) private var toasts
    @State private var confirmsSignOut = false
    @State private var confirmsUnsyncedSignOut = false

    var body: some View {
        Section("Account") {
            // Verbatim: an address is data, never a localization key or format string.
            Label {
                if let email = account.session?.email { Text(verbatim: email) } else { Text("Signed in") }
            } icon: {
                Image(systemName: providerSymbol).foregroundStyle(.accent)
            }
            .foregroundStyle(.ink)
            .folioFont(.body)
            .frame(minHeight: Spacing.minHitTarget)
            if account.status == .ready {
                SyncStatusRow()
                Button { Task { await sync.syncNow() } } label: {
                    ProfileRowLabel(title: "Sync now", image: "folio.sync")
                }
                .disabled(sync.status == .syncing)
                .accessibilityIdentifier("syncNow")
            } else {
                Button { routes.flow = .continuing } label: {
                    ProfileRowLabel(title: account.status == .locked ? "Unlock your diary" : "Finish setting up sync",
                                    systemImage: "lock.open")
                }
            }
            NavigationLink { DevicesView() } label: {
                ProfileRowLabel(title: "Devices", image: "folio.devices")
            }
            if account.session?.canInvite == true {
                NavigationLink { InvitesView() } label: {
                    ProfileRowLabel(title: "Invite a friend", image: "folio.invite")
                }
                .accessibilityIdentifier("profile.invites")
            }
            if account.status == .ready {
                Button(action: showRecoveryKey) {
                    ProfileRowLabel(title: "Recovery key", systemImage: "key")
                }
                Button { routes.showsLink = true } label: {
                    ProfileRowLabel(title: "Link a browser or device", systemImage: "qrcode.viewfinder")
                }
                .accessibilityIdentifier("linkDevice")
            }
            Button { confirmsSignOut = true } label: {
                ProfileRowLabel(title: "Sign out", systemImage: "rectangle.portrait.and.arrow.right")
            }
            // On the row, so the dialog points at it.
            .confirmationDialog("Sign out of Folio on this iPhone?", isPresented: $confirmsSignOut, titleVisibility: .visible) {
                Button("Sign out", role: .destructive, action: signOut)
            } message: {
                Text("Your diary stays in your account and comes back when you sign in again. This iPhone goes back to a fresh Folio.")
            }
            .alert("Some changes aren't in your account yet", isPresented: $confirmsUnsyncedSignOut) {
                Button("Sign out anyway", role: .destructive) { Task { await finishSignOut() } }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Connect to the internet and they'll upload. Signing out now removes them from this iPhone for good.")
            }
            Button { routes.showsDelete = true } label: {
                Label("Delete account", image: "folio.trash")
                    .foregroundStyle(.danger)
                    .folioFont(.body)
                    .frame(minHeight: Spacing.minHitTarget)
            }
        }
        .listRowBackground(ProfileRowBackground())
    }

    /// Like any app you sign in to: everything reaches the account first, then this iPhone is cleared.
    private func signOut() {
        Task {
            guard await account.sync?.flush() ?? true else {
                confirmsUnsyncedSignOut = true
                return
            }
            await finishSignOut()
        }
    }

    private func finishSignOut() async {
        await account.signOut(keepLocalData: false, store: store)
        toasts.show(ToastMessage(text: "Signed out. Sign in to bring your diary back.", systemImage: "rectangle.portrait.and.arrow.right"))
    }

    private var providerSymbol: String {
        let providers = account.session?.providers ?? []
        if providers.contains("apple") { return "apple.logo" }
        if providers.contains("google") { return "g.circle" }
        return "envelope"
    }

    private func showRecoveryKey() {
        guard let key = account.storedRecoveryKey else {
            toasts.show(ToastMessage(text: "This device doesn't have the recovery key. Open Folio where you created it.", systemImage: "key"))
            return
        }
        Task {
            do throws(LinkApprovalError) {
                try await account.authenticateOwner(reason: String(localized: "Show your recovery key"))
                routes.shownRecoveryKey = AccountRoutes.ShownKey(key: key)
            } catch {}
        }
    }
}

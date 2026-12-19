import FolioCrypto
import SwiftUI

/// What Profile → Account is showing. Owned by `ProfileView` and presented there, not inside
/// the List: a sheet attached to a List section doesn't present reliably, and the section
/// itself is replaced when signing in finishes — which would close the flow half-way.
@Observable
final class AccountRoutes {
    enum FlowStart: Identifiable {
        case email, continuing
        var id: Self { self }
    }

    struct ShownKey: Identifiable {
        let id = UUID()
        let key: RecoveryKey
    }

    var flow: FlowStart?
    var shownRecoveryKey: ShownKey?
    var showsLink = false
    var showsDelete = false
}

/// Presents everything `AccountRoutes` asks for. Attach to the Profile List.
struct AccountPresentations: ViewModifier {
    @Bindable var routes: AccountRoutes

    func body(content: Content) -> some View {
        content
            .fullScreenCover(item: $routes.flow) { start in
                AccountFlowView(startsWithEmail: start == .email) { routes.flow = nil }
                    .privacyCovered()
            }
            .sheet(item: $routes.shownRecoveryKey) { shown in
                RecoveryKeyView(key: shown.key, confirming: false)
                    .background { AuraBackground() }
                    .presentationDragIndicator(.visible)
                    .privacyCovered()
            }
            // Every presentation gets its own cover: sheets sit above the root's overlay.
            .sheet(isPresented: $routes.showsLink) { LinkDeviceView().privacyCovered() }
            .sheet(isPresented: $routes.showsDelete) { DeleteAccountView().privacyCovered() }
    }
}

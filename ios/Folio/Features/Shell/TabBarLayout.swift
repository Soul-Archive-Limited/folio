import SwiftUI

/// Where Folio's own iPhone tab bar put its parts, in window coordinates (December 2026). The
/// tour and the design guide ring these; on iPad, where the system bar stays, they're empty and
/// the overlays measure the system bar instead (`TabBarPlatterReader`).
@Observable
final class TabBarLayout {
    var platter: CGRect?
    var add: CGRect?
    var items: [AppTab: CGRect] = [:]
}

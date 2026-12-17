import Foundation

/// Geometry of the "+" (SPEC §2): since December 2026 a circle beside the tab bar in every
/// design. The greeting mark travels toward it; lists keep the old clearance above the bar.
enum FloatingButtonMetrics {
    static let diameter: Double = 56
    /// Distance from the screen's trailing edge to the "+" circle's centre (iPhone 17 Pro).
    static let centerInsetTrailing: Double = 52
    /// Distance from the screen's bottom edge to the "+" circle's centre (iPhone 17 Pro).
    static let centerInsetBottom: Double = 52
    /// Space a scrolling list leaves above the tab bar so the floating "+" never sits on a
    /// row: the button plus its 16 pt gap (owner review, Batch A).
    static let clearance: Double = diameter + Spacing.m

    /// Toasts rest just above the tab bar, centred on the "+" row (toast 52 pt, button 56 pt).
    /// Measured from the tab content's bottom edge, which is already above the tab bar.
    static let toastBottomPadding: Double = Spacing.m + 2
}

import SwiftUI

extension EnvironmentValues {
    /// The design in use (Batch P), set once at the root from the device preference so views
    /// deep in the tree (42 day cells) read it without each watching `UserDefaults`.
    @Entry var appDesign: AppDesign = .classic

    /// Scrolls the enclosing screen so the view with this id sits above the keyboard. The
    /// calendar's snapping scroll doesn't follow a focused field on its own, so the inline
    /// add-a-to-do field asks for it (Batch P).
    @Entry var revealInScroll: ScrollReveal?
}

/// The reveal action. Equal to itself always: the proxy it calls into never changes for a
/// screen, so a new closure each render needn't redraw the views that read it.
struct ScrollReveal: Equatable {
    let action: (String) -> Void

    func callAsFunction(_ id: String) { action(id) }

    static func == (lhs: ScrollReveal, rhs: ScrollReveal) -> Bool { true }
}

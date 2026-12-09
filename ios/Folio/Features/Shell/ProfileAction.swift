import SwiftUI

/// Daylight and Atlas keep four tabs and the "+" circle, like their approved previews, so
/// Profile opens as a sheet from a round button on the calendar (Batch P polish). Classic
/// keeps its Profile tab and sets neither value.
struct ProfileAction: Sendable {
    let perform: @MainActor @Sendable () -> Void

    @MainActor func callAsFunction() { perform() }
}

extension EnvironmentValues {
    /// Set by the tab view in Daylight and Atlas: opens the Profile sheet.
    @Entry var openProfile: ProfileAction?
    /// Set inside the Profile sheet: closes it.
    @Entry var closeProfile: ProfileAction?
}

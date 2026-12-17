import SwiftUI

/// Daylight's day panel sits on a white sheet with a grabber that rises over the photo sky
/// (Batch P polish, from the approved preview). Dragging it up collapses the month, as before.
/// Other designs pass through unchanged.
struct DaylightSheetSurface: ViewModifier {
    let isOn: Bool

    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        if isOn {
            let dark = colorScheme == .dark
            let shape = UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28, style: .continuous)
            content
                .padding(.top, Spacing.s)
                .background(alignment: .top) {
                    shape
                        .fill(.daylightSheet.opacity(dark ? 0.97 : 0.94))
                        // A fine top edge: in Dark Mode the sheet and the night sky blended (owner review).
                        .overlay {
                            shape.strokeBorder(
                                LinearGradient(colors: [.white.opacity(dark ? 0.16 : 0.9), .white.opacity(0)],
                                               startPoint: .top, endPoint: .init(x: 0.5, y: 0.04)),
                                lineWidth: 1)
                        }
                        .shadow(color: dark ? .black.opacity(0.55) : .daylightLilac.opacity(0.35), radius: 18, y: -6)
                        // Runs on past the content, so the page never shows below a short day.
                        .padding(.bottom, -800)
                        .overlay(alignment: .top) {
                            Capsule().fill(.daylightRing).frame(width: 40, height: 5).padding(.top, 8)
                        }
                }
                // Clear of the week row's dots when the month is collapsed (they sat under the edge).
                .padding(.top, Spacing.s)
        } else {
            content
        }
    }
}

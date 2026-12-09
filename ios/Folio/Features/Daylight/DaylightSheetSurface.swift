import SwiftUI

/// Daylight's day panel sits on a white sheet with a grabber that rises over the photo sky
/// (Batch P polish, from the approved preview). Dragging it up collapses the month, as before.
/// Other designs pass through unchanged.
struct DaylightSheetSurface: ViewModifier {
    let isOn: Bool

    func body(content: Content) -> some View {
        if isOn {
            content
                .padding(.top, Spacing.s)
                .background(alignment: .top) {
                    UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28, style: .continuous)
                        .fill(.daylightSheet.opacity(0.94))
                        .shadow(color: .daylightLilac.opacity(0.35), radius: 18, y: -6)
                        // Runs on past the content, so the page never shows below a short day.
                        .padding(.bottom, -800)
                        .overlay(alignment: .top) {
                            Capsule().fill(.daylightRing).frame(width: 40, height: 5).padding(.top, 8)
                        }
                }
        } else {
            content
        }
    }
}

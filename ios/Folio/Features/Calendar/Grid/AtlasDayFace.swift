import SwiftUI

/// An Atlas day (Batch P polish, from the owner's approved preview): a contact-sheet frame —
/// the day's photo, a lifted tile for a page without one, a dark tile otherwise — with the
/// date small in the top-left corner and one dot in the bottom-right: open to-dos (green), a
/// page without a photo (lilac) or calendar events (amber). Today has a lilac ring; days ahead
/// are dimmed.
struct AtlasDayFace: View {
    let state: DayCellState
    let size: Double
    let isFuture: Bool

    static let radius: Double = 12

    var body: some View {
        ZStack(alignment: .topLeading) {
            if let photoID = state.thumbnailPhotoID {
                PhotoTile(photoID: photoID, cornerRadius: Self.radius)
                LinearGradient(colors: [.black.opacity(0.35), .clear], startPoint: .topLeading, endPoint: .center)
            } else {
                RoundedRectangle(cornerRadius: Self.radius)
                    .fill(state.marker?.hasEntries == true ? Color.atlasTileWritten : Color.atlasTile)
            }
            Text(state.day.day, format: .number)
                .font(.system(size: max(size * 0.25, 11), weight: .bold))
                .monospacedDigit()
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.6), radius: 2, y: 1)
                .padding(.leading, size * 0.12)
                .padding(.top, size * 0.08)
            if let dot {
                Circle().fill(dot).frame(width: 6, height: 6)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    .padding(5)
                    .accessibilityHidden(true)
            }
        }
        .frame(width: size, height: size)
        .clipShape(.rect(cornerRadius: Self.radius))
        .overlay {
            if state.isToday { RoundedRectangle(cornerRadius: Self.radius).strokeBorder(Color.themed(.atlasRing), lineWidth: 2) }
        }
        .opacity(isFuture && !state.isToday ? 0.45 : 1)
    }

    private var dot: Color? {
        guard let marker = state.marker else { return state.hasEvents ? .daylightEvent : nil }
        if marker.openTaskCount > 0 { return .atlasTask }
        if marker.hasEntries, state.thumbnailPhotoID == nil { return .atlasPage }
        return state.hasEvents ? .daylightEvent : nil
    }
}

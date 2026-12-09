import SwiftUI

/// A Daylight day (Batch P polish, from the owner's approved preview): a circle — the day's
/// photo dimmed a little, white for days gone by, open for days ahead, solid accent when
/// selected with a ring around it — and up to three small dots under it: a page (accent), to-dos
/// (green, pale once all are done) and calendar events (amber). Today is an accent ring.
struct DaylightDayFace: View {
    let state: DayCellState
    let size: Double
    let isFuture: Bool

    static let dot: Double = 5
    static let dotGap: Double = 3

    var body: some View {
        let diameter = size - Self.dot - Self.dotGap - 1
        VStack(spacing: Self.dotGap) {
            circle(diameter)
            dots
        }
        .frame(width: size, height: size)
    }

    private func circle(_ diameter: Double) -> some View {
        ZStack {
            if let photoID = state.thumbnailPhotoID {
                PhotoTile(photoID: photoID, cornerRadius: diameter / 2)
                Circle().fill(.black.opacity(0.28))
            } else if state.isSelected {
                Circle().fill(.accentStrong)
            } else {
                Circle().fill(isFuture ? AnyShapeStyle(.clear) : AnyShapeStyle(.daylightSheet.opacity(0.85)))
                Circle().strokeBorder(.daylightRing, lineWidth: 1)
            }
            Text(state.day.day, format: .number)
                .font(.system(size: diameter * 0.37, weight: isBold ? .bold : .medium))
                .monospacedDigit()
                .foregroundStyle(numberStyle)
                .shadow(color: state.thumbnailPhotoID == nil ? .clear : .black.opacity(0.35), radius: 2)
            if state.isToday, !state.isSelected {
                Circle().strokeBorder(.accent, lineWidth: 2)
            }
        }
        .frame(width: diameter, height: diameter)
        .clipShape(.circle)
        // Selected: a page-coloured gap, then the accent ring.
        .padding(state.isSelected ? 2.5 : 0)
        .overlay {
            if state.isSelected { Circle().strokeBorder(.accent, lineWidth: 2) }
        }
        .padding(state.isSelected ? -2.5 : 0)
    }

    private var dots: some View {
        HStack(spacing: Self.dotGap) {
            dot(state.marker?.hasEntries == true ? AnyShapeStyle(.accent) : AnyShapeStyle(.clear))
            dot(taskStyle)
            dot(state.hasEvents ? AnyShapeStyle(.daylightEvent) : AnyShapeStyle(.clear))
        }
        .frame(height: Self.dot)
        .accessibilityHidden(true)
    }

    private func dot(_ style: AnyShapeStyle) -> some View {
        Circle().fill(style).frame(width: Self.dot, height: Self.dot)
    }

    private var taskStyle: AnyShapeStyle {
        guard let marker = state.marker, marker.hasTasks else { return AnyShapeStyle(.clear) }
        return marker.openTaskCount > 0 ? AnyShapeStyle(.daylightTask) : AnyShapeStyle(.daylightTaskDone)
    }

    private var isBold: Bool { state.isSelected || state.isToday || state.thumbnailPhotoID != nil }

    private var numberStyle: AnyShapeStyle {
        if state.thumbnailPhotoID != nil || state.isSelected { return AnyShapeStyle(.white) }
        if state.isToday { return AnyShapeStyle(.accentText) }
        return isFuture ? AnyShapeStyle(.daylightMuted) : AnyShapeStyle(.daylightInk)
    }
}

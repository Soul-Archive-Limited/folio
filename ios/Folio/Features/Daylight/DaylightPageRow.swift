import SwiftUI

/// A page in Daylight's day sheet: a white card with the page's photo (or a pen tile), its
/// title, time and place, and its mood as a ring glyph (Batch P polish, from the approved preview).
struct DaylightPageRow: View {
    let entry: Entry

    var body: some View {
        HStack(spacing: Spacing.s) {
            thumbnail
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body.weight(.bold))
                    .foregroundStyle(.daylightInk)
                    .lineLimit(1)
                if !meta.isEmpty {
                    Text(meta)
                        .font(.caption)
                        .foregroundStyle(.daylightLabel)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
            if let mood = entry.mood.flatMap(Mood.init(rawValue:)) {
                HStack(spacing: 4) {
                    MoodGlyph(mood: mood, size: 13)
                    Text(mood.title).font(.caption2.weight(.bold))
                }
                .foregroundStyle(.accentText)
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(.daylightSoft, in: .capsule)
            }
        }
        .padding(Spacing.xs)
        .background(.daylightSheet, in: .rect(cornerRadius: 18, style: .continuous))
        .shadow(color: .daylightLilac.opacity(0.3), radius: 10, y: 5)
        .contentShape(.rect(cornerRadius: 18))
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var thumbnail: some View {
        if let photo = entry.orderedPhotos.first {
            PhotoTile(photoID: photo.id, cornerRadius: 13)
                .frame(width: 54, height: 54)
        } else {
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(.daylightSoft)
                .frame(width: 54, height: 54)
                .overlay { Image(.folioPageNew).foregroundStyle(.accent) }
                .accessibilityHidden(true)
        }
    }

    private var title: String {
        let trimmed = entry.title.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { return trimmed }
        let firstLine = entry.bodyMarkdown.split(separator: "\n").first.map(String.init) ?? ""
        return firstLine.isEmpty ? String(localized: "Untitled page") : firstLine
    }

    private var meta: String {
        var parts: [String] = []
        if let minutes = entry.minutesFromMidnight {
            parts.append(String(format: "%02d:%02d", minutes / 60, minutes % 60))
        }
        if let place = entry.placeName, !place.isEmpty { parts.append(place) }
        return parts.joined(separator: " · ")
    }
}

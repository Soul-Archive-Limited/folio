import SwiftUI

/// Daylight's Timeline card (Batch P polish, from the approved preview): a white card with
/// the page's photo on the left, the date in accent capitals, the title and one line of it.
struct DaylightJournalCard: View {
    let entry: Entry

    var body: some View {
        HStack(spacing: Spacing.s) {
            thumbnail
            VStack(alignment: .leading, spacing: 3) {
                if let day = entry.day {
                    Text(day.utcDate.formatted(Date.FormatStyle(timeZone: .gmt).weekday(.abbreviated).day().month(.wide)))
                        .textCase(.uppercase)
                        .font(.caption2.weight(.bold))
                        .tracking(0.6)
                        .foregroundStyle(.accentText)
                }
                Text(entry.displayTitle)
                    .font(.body.weight(.bold))
                    .foregroundStyle(.daylightInk)
                    .lineLimit(1)
                if !excerpt.isEmpty {
                    Text(excerpt)
                        .font(.footnote)
                        .foregroundStyle(.daylightLabel)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
            if let mood = entry.mood.flatMap(Mood.init(rawValue:)) {
                MoodGlyph(mood: mood, size: 14).accessibilityLabel(mood.title)
            }
        }
        .padding(Spacing.xs)
        .padding(.trailing, Spacing.xs)
        .background(.daylightSheet, in: .rect(cornerRadius: 22, style: .continuous))
        .shadow(color: .daylightLilac.opacity(0.3), radius: 12, y: 6)
        .contentShape(.rect(cornerRadius: 22))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("entry-card")
    }

    @ViewBuilder private var thumbnail: some View {
        if let photo = entry.orderedPhotos.first {
            PhotoTile(photoID: photo.id, cornerRadius: 16)
                .frame(width: 70, height: 70)
        } else {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.daylightSoft)
                .frame(width: 70, height: 70)
                .overlay { Image(.folioPageNew).font(.title3).foregroundStyle(.accent) }
                .accessibilityHidden(true)
        }
    }

    private var excerpt: String {
        let lines = MarkdownCodec.document(from: entry.bodyMarkdown).plainText.split(whereSeparator: \.isNewline)
        return lines.dropFirst(entry.title.isEmpty ? 1 : 0).joined(separator: " ")
    }
}

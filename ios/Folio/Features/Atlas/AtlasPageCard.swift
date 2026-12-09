import SwiftUI

/// A page in Atlas's day view (Batch P): a tall photo card with the title over it, or — for a
/// page without a photo — its words on glass. Time and mood sit on a small glass chip.
struct AtlasPageCard: View {
    let entry: Entry
    let calendar: Calendar

    var body: some View {
        let photo = entry.orderedPhotos.first
        ZStack(alignment: .bottomLeading) {
            if let photo {
                FullPhotoImage(photoID: photo.id, rendition: .display, maxPixel: 900)
                LinearGradient(colors: [.clear, .black.opacity(0.75)], startPoint: .center, endPoint: .bottom)
            } else {
                Rectangle().fill(.white.opacity(0.08))
                Text(preview)
                    .font(.system(.title3, design: .serif))
                    .foregroundStyle(.ink)
                    .lineLimit(7)
                    .padding(.horizontal, Spacing.m)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.top, 56)
            }
            VStack(alignment: .leading, spacing: 2) {
                if !entry.title.isEmpty || photo != nil {
                    Text(entry.displayTitle)
                        .font(.headline)
                        .foregroundStyle(photo != nil ? AnyShapeStyle(.white) : AnyShapeStyle(.ink))
                        .lineLimit(2)
                }
                if let place = entry.place {
                    Text(place.name)
                        .font(.caption)
                        .foregroundStyle(photo != nil ? AnyShapeStyle(.white.opacity(0.75)) : AnyShapeStyle(.inkSecondary))
                        .lineLimit(1)
                }
            }
            .padding(Spacing.m)
        }
        .overlay(alignment: .topLeading) { chip }
        .frame(width: 220, height: 290)
        .clipShape(.rect(cornerRadius: 26))
        .overlay { RoundedRectangle(cornerRadius: 26).strokeBorder(.white.opacity(0.14), lineWidth: 1) }
        .shadow(color: .black.opacity(0.35), radius: 18, y: 10)
        .contentShape(.rect(cornerRadius: 26))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("atlas.page")
    }

    @ViewBuilder private var chip: some View {
        let mood = entry.mood.flatMap(Mood.init(rawValue:))
        if time != nil || mood != nil {
            HStack(spacing: Spacing.xxs) {
                if let time { Text(time, format: .dateTime.hour().minute()) }
                if let mood {
                    MoodGlyph(mood: mood, size: 11)
                    Text(mood.title)
                }
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, Spacing.xs)
            .padding(.vertical, 5)
            .glassEffect(.regular.tint(.black.opacity(0.3)), in: .capsule)
            .padding(Spacing.s)
        }
    }

    private var preview: String {
        MarkdownCodec.document(from: entry.bodyMarkdown).plainText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var time: Date? {
        guard let minutes = entry.minutesFromMidnight, let day = entry.day else { return nil }
        return calendar.date(byAdding: .minute, value: minutes, to: day.startDate(in: calendar))
    }
}

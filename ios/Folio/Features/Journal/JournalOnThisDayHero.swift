import SwiftUI

/// The top of Daylight's and Atlas's Journal (Batch P polish, from the approved previews): a
/// page written on today's date in an earlier year, as a photo card — "On this day · 2025",
/// its title and how long ago. Nothing shows when there's none.
struct JournalOnThisDayHero: View {
    @Environment(DiaryStore.self) private var store

    var body: some View {
        let today = store.today
        let earlier = store.entriesOnSameDay(as: today, excluding: UUID()).filter { ($0.day?.year ?? .max) < today.year }
        if let entry = earlier.first(where: { !$0.orderedPhotos.isEmpty }) ?? earlier.first, let year = entry.day?.year {
            NavigationLink(value: entry.id) {
                card(entry: entry, year: year, yearsAgo: today.year - year)
            }
            .buttonStyle(.pressable)
            .padding(.horizontal, Spacing.sideMargin)
            .accessibilityIdentifier("journal.onThisDay")
        }
    }

    private func card(entry: Entry, year: Int, yearsAgo: Int) -> some View {
        Color.clear
            .frame(height: 150)
            .overlay {
                if let photo = entry.orderedPhotos.first {
                    FullPhotoImage(photoID: photo.id, rendition: .display, maxPixel: 1080)
                } else {
                    LinearGradient(colors: [.accentStrong, .daylightLilac], startPoint: .topLeading, endPoint: .bottomTrailing)
                }
            }
            .overlay {
                LinearGradient(colors: [.clear, .black.opacity(0.65)], startPoint: .center, endPoint: .bottom)
            }
            .overlay(alignment: .topLeading) {
                Text(yearsAgo == 1 ? "On this day · a year ago" : "On this day · \(yearsAgo) years ago")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .frame(height: 26)
                    .glassEffect(.regular.tint(.black.opacity(0.3)), in: .capsule)
                    .padding(Spacing.s)
            }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.displayTitle).font(.title3.weight(.bold)).lineLimit(1)
                    Text(Self.subtitle(entry: entry, year: year))
                        .font(.footnote)
                        .lineLimit(1)
                        .opacity(0.85)
                }
                .foregroundStyle(.white)
                .padding(Spacing.m)
            }
            .clipShape(.rect(cornerRadius: 24, style: .continuous))
            .contentShape(.rect(cornerRadius: 24))
            .shadow(color: .black.opacity(0.18), radius: 14, y: 8)
            .accessibilityElement(children: .combine)
    }

    /// The page's first words, or the year when it has none.
    private static func subtitle(entry: Entry, year: Int) -> String {
        let words = MarkdownCodec.document(from: entry.bodyMarkdown).plainText
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return words.isEmpty ? String(year) : "\(year) · \(words)"
    }
}

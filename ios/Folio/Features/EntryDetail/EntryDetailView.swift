import SwiftUI

/// One entry (SPEC §6.5): photos, date, category, title, body and place, plus Edit, Share and
/// a menu with Change date, Duplicate and Delete.
struct EntryDetailView: View {
    let entryID: UUID

    @Environment(DiaryStore.self) private var store
    @Environment(ToastCenter.self) private var toasts
    @Environment(\.newItemRequest) private var request
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appDesign) private var design
    @State private var showsDateSheet = false
    @State private var fullScreenPhoto: UUID?
    @State private var shareKind: EntryShareKind?

    var body: some View {
        Group {
            if let entry = store.entry(id: entryID) {
                content(entry)
            } else {
                EmptyStateView(systemImage: "doc", message: "This entry was deleted.")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background { AuraBackground() }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(_ entry: Entry) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.m) {
                let photos = entry.orderedPhotos
                if !photos.isEmpty {
                    if design == .classic {
                        PhotoCarousel(photoIDs: photos.map(\.id)) { fullScreenPhoto = $0 }
                    } else {
                        // Daylight and Atlas: the photo opens the page edge to edge (Batch P polish).
                        PhotoCarousel(photoIDs: photos.map(\.id), onOpen: { fullScreenPhoto = $0 }, cornerRadius: 0, heroHeight: 420)
                            .overlay(alignment: .bottom) {
                                LinearGradient(colors: [design.pageColor.opacity(0), design.pageColor], startPoint: .top, endPoint: .bottom)
                                    .frame(height: 90)
                                    .allowsHitTesting(false)
                            }
                            .padding(.horizontal, -Spacing.sideMargin)
                    }
                }
                if let day = entry.day {
                    Text(dateLine(day: day, minutes: entry.minutesFromMidnight))
                        .modifier(PageTextStyle(classic: .caption, font: .footnote.weight(.semibold), isClassic: design == .classic))
                        .foregroundStyle(design == .classic ? AnyShapeStyle(.inkSecondary) : AnyShapeStyle(.accentText))
                }
                let mood = entry.mood.flatMap(Mood.init(rawValue:))
                let category = store.category(id: entry.categoryID)
                if mood != nil || category != nil {
                    HStack(spacing: Spacing.s) {
                        if let category { CategoryTag(category: category) }
                        if let mood {
                            HStack(spacing: Spacing.xxs) {
                                MoodGlyph(mood: mood, size: 14)
                                Text(mood.title).folioFont(.caption).foregroundStyle(.inkSecondary)
                            }
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel(String(localized: "Mood, \(mood.title)"))
                        }
                    }
                }
                if !entry.title.isEmpty {
                    Text(entry.title)
                        .modifier(PageTextStyle(classic: .title2, font: .system(size: 32, weight: .bold), tracking: -0.8,
                                                isClassic: design == .classic))
                        .foregroundStyle(.ink)
                        .accessibilityAddTraits(.isHeader)
                }
                EntryBodyText(markdown: entry.bodyMarkdown, writingFont: writingFont)
                if let place = entry.place {
                    EntryPlaceCard(place: place)
                }
                if let day = entry.day {
                    SameDayOtherYears(day: day, excluding: entry.id)
                }
            }
            .padding(.horizontal, Spacing.sideMargin)
            .padding(.bottom, Spacing.xxxl)
        }
        .ignoresSafeArea(edges: hasHero(entry) ? .top : [])
        .toolbarBackgroundVisibility(hasHero(entry) ? .hidden : .automatic, for: .navigationBar)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button("Edit", image: .folioPageNew) { request?.send(.editEntry(entry.id)) }
                // A small menu that says exactly what's shared (owner's iPhone test, Batch E).
                Menu("Share", systemImage: "square.and.arrow.up") { EntryShareMenu(entry: entry) { shareKind = $0 } }
                    .accessibilityIdentifier("entry.share")
                Menu("More", systemImage: "ellipsis") {
                    Button("Change date", image: .folioCalendar) { showsDateSheet = true }
                    Button("Duplicate", systemImage: "plus.square.on.square") { duplicate(entry) }
                    Divider()
                    Button("Delete", image: .folioTrash, role: .destructive) { delete(entry) }
                }
            }
        }
        .sheet(isPresented: $showsDateSheet) {
            ChangeDateSheet(entry: entry)
        }
        .entryShare($shareKind, entry: entry)
        .fullScreenCover(item: $fullScreenPhoto) { photoID in
            FullScreenPhotoViewer(photoIDs: entry.orderedPhotos.map(\.id), initial: photoID)
                .privacyCovered()
        }
    }

    /// Daylight and Atlas open a page with photos on a full-bleed photo.
    private func hasHero(_ entry: Entry) -> Bool {
        design != .classic && !entry.orderedPhotos.isEmpty
    }

    private var writingFont: WritingFont {
        WritingFont(rawValue: store.settings().writingFont) ?? .newYork
    }

    private func dateLine(day: DayKey, minutes: Int?) -> String {
        let date = day.utcDate.formatted(Date.FormatStyle(timeZone: .gmt).weekday(.wide).day().month(.wide).year())
        guard let minutes else { return date }
        let calendar = store.calendar
        let time = calendar.date(byAdding: .minute, value: minutes, to: day.startDate(in: calendar)) ?? .now
        return "\(date) · \(time.formatted(.dateTime.hour().minute()))"
    }

    private func duplicate(_ entry: Entry) {
        if store.duplicate(entry) != nil {
            toasts.show(ToastMessage(text: "Entry duplicated", systemImage: "plus.square.on.square"))
        }
    }

    /// Moves the entry and its photos to Recently Deleted; no "Are you sure?" (SPEC §5.2).
    private func delete(_ entry: Entry) {
        store.trash(entry)
        dismiss()
        toasts.show(.movedToTrash { store.restoreFromTrash(entry) })
    }
}

/// Classic's text styles, or Daylight's and Atlas's larger page type (Batch P polish).
private struct PageTextStyle: ViewModifier {
    let classic: FolioTextStyle
    let font: Font
    var tracking: Double = 0
    let isClassic: Bool

    func body(content: Content) -> some View {
        if isClassic { content.folioFont(classic) } else { content.font(font).tracking(tracking) }
    }
}

extension UUID: @retroactive Identifiable {
    public var id: UUID { self }
}

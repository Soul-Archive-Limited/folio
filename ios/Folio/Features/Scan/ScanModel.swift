import Foundation

/// Bringing in a paper diary page (Batch J): pages from the document camera or Photos → text
/// read on the device → a suggested date → added to the page being written, the scans as photos
/// and the text to edit.
@Observable
final class ScanModel {
    enum Phase: Equatable { case choosing, reading, review }

    private(set) var phase = Phase.choosing
    private(set) var images: [Data] = []
    var text = ""
    var day: DayKey
    private(set) var suggestedDay: DayKey?
    private(set) var isAdding = false
    private let composer: ComposerModel

    init(composer: ComposerModel) {
        self.composer = composer
        day = composer.day
    }

    /// The scans the page has room for: 10 photos in all (SPEC §5), counting its own.
    private(set) var keptImages: [Data] = []
    var droppedPages: Int { images.count - keptImages.count }

    func read(_ pages: [Data], today: DayKey) async {
        guard !pages.isEmpty else { return }
        images = pages
        keptImages = Array(pages.prefix(composer.remainingPhotoSlots))
        phase = .reading
        let result = await PageReader.read(pages)
        text = result.text
        suggestedDay = PageDateFinder.suggest(in: result.pages.first ?? "", today: today)
            ?? PageDateFinder.suggest(in: result.text, today: today)
        // An empty new page takes the date on the paper; one with writing keeps its day unless asked.
        if let suggestedDay, composer.isNew, !composer.hasContent { day = suggestedDay }
        phase = .review
    }

    /// Adds the text and the scans (GPS stripped and resized like any photo) to the page.
    func add() async {
        isAdding = true
        defer { isAdding = false }
        composer.day = day
        composer.insertScannedText(text)
        for image in keptImages { await composer.addPhoto(data: image) }
    }
}

import SwiftUI

/// The three designs, one card each (Batch P). Picking one applies it at once — the whole
/// app changes behind the picker — and nothing in the diary changes with it.
struct DesignPickerList: View {
    @Binding var selection: AppDesign
    var suggested: AppDesign?

    @Environment(DiaryStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let photoID = store.latestPhotoID
        VStack(spacing: Spacing.m) {
            ForEach(order) { design in
                DesignOptionCard(design: design, isSelected: selection == design, isSuggested: design == suggested,
                                 photoID: photoID) {
                    withAnimation(FolioMotion.standard(reduceMotion: reduceMotion)) { selection = design }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }

    /// The suggestion first, then the new looks, then Classic.
    private var order: [AppDesign] {
        let base: [AppDesign] = [.daylight, .atlas, .classic]
        guard let suggested else { return base }
        return [suggested] + base.filter { $0 != suggested }
    }
}

import SwiftUI

/// The compact title with the Timeline / Photos toggle beside it, then the category chips.
/// "Write for a past day" lives in the top bar (Batch I: one row less, one pill less).
struct JournalControls: View {
    @Bindable var model: JournalModel

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.appDesign) private var design
    @Environment(DiaryStore.self) private var store
    @Namespace private var toggle

    var body: some View {
        // Batch O: at accessibility sizes the title beside the four-mode toggle split into
        // "Jour-nal"; there the toggle goes under the title, and its icons stop growing.
        let header = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.s))
            : AnyLayout(HStackLayout(alignment: .center))
        VStack(alignment: .leading, spacing: Spacing.s) {
            header {
                CompactTitleText(title: "Journal")
                if !dynamicTypeSize.isAccessibilitySize { Spacer() }
                GlassEffectContainer(spacing: Spacing.xs) {
                    HStack(spacing: 4) {
                        ForEach(JournalModel.Mode.available(in: design)) { mode in
                            Button {
                                withAnimation(FolioMotion.standard(reduceMotion: reduceMotion)) { model.mode = mode }
                            } label: {
                                Label { Text(mode.title) } icon: { mode.icon }
                                    .labelStyle(.iconOnly)
                                    .padding(.horizontal, Spacing.s)
                                    .frame(minWidth: Spacing.minHitTarget, minHeight: 36)
                                    .contentShape(.capsule)
                            }
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(model.mode == mode ? AnyShapeStyle(.white) : AnyShapeStyle(.ink))
                            .background {
                                if model.mode == mode {
                                    Capsule().fill(.accentStrong).matchedGeometryEffect(id: "mode", in: toggle)
                                }
                            }
                            .accessibilityAddTraits(model.mode == mode ? .isSelected : [])
                        }
                    }
                    .padding(2)
                    .glassEffect(.regular, in: .capsule)
                }
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
            .padding(.horizontal, Spacing.sideMargin)
            // Daylight and Atlas: how much this month holds, under the title (Batch P polish).
            if design != .classic {
                Text(monthLine)
                    .font(.subheadline)
                    .foregroundStyle(.inkSecondary)
                    .padding(.horizontal, Spacing.sideMargin)
                    .padding(.top, -Spacing.xs)
            }
            if model.mode != .year && model.mode != .months { CategoryFilterBar(selection: $model.filter) }
        }
    }
}

private extension JournalControls {
    /// "6 pages this December".
    var monthLine: String {
        let month = store.today.monthKey
        let count = AtlasCover.counts(for: month, store: store, firstWeekday: store.calendar.firstWeekday).pages
        let name = month.firstDay.utcDate.formatted(Date.FormatStyle(timeZone: .gmt).month(.wide))
        return String(AttributedString(localized: "^[\(count) page](inflect: true) this \(name)").characters)
    }
}

extension JournalModel.Mode {
    var title: LocalizedStringKey {
        switch self {
        case .timeline: "Timeline"
        case .photos: "Photos"
        case .year: "Year in Pixels"
        case .places: "Places"
        case .months: "Months"
        }
    }

    var symbol: String {
        switch self {
        case .timeline: "list.bullet.below.rectangle"
        case .photos: "square.grid.3x3"
        case .year: "square.grid.4x3.fill"
        case .places: "map"
        case .months: "photo.stack"
        }
    }

    /// Places uses Folio's own map glyph (Batch N); the others keep their SF Symbols.
    var icon: Image {
        self == .places ? Image(.folioMap) : Image(systemName: symbol)
    }
}

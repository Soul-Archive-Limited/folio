import SwiftUI

/// Atlas's month header (Batch P): the month's own cover photo with its whole name across it,
/// the year (tap → Jump sheet), previous / next month, search and the category filter.
struct AtlasMonthHero: View {
    @Bindable var model: CalendarModel
    let firstWeekday: Int

    @Environment(DiaryStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let month = model.visibleMonth
        let counts = AtlasCover.counts(for: month, store: store, firstWeekday: firstWeekday)
        ZStack(alignment: .bottomLeading) {
            AtlasCoverImage(photoID: AtlasCover.photoID(for: month, store: store, firstWeekday: firstWeekday))
                .id(month)
                .transition(.opacity)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                AtlasMonthName(month: month)
                Text(countLine(counts))
                    .folioFont(.callout)
                    .foregroundStyle(.white.opacity(0.85))
            }
            .padding(.horizontal, Spacing.m)
            .padding(.bottom, Spacing.m)
        }
        .frame(height: 236)
        .frame(maxWidth: .infinity)
        .overlay(alignment: .top) { controls(month) }
        .clipShape(.rect(cornerRadius: 30))
        .shadow(color: .black.opacity(0.45), radius: 22, y: 14)
        .animation(FolioMotion.standard(reduceMotion: reduceMotion), value: month)
        .gesture(
            DragGesture(minimumDistance: 24)
                .onEnded { value in
                    guard abs(value.translation.width) > abs(value.translation.height), abs(value.translation.width) > 40 else { return }
                    model.page(by: value.translation.width < 0 ? 1 : -1, reduceMotion: reduceMotion)
                }
        )
        .accessibilityElement(children: .contain)
    }

    private func controls(_ month: MonthKey) -> some View {
        HStack(spacing: Spacing.xs) {
            Button { model.showsJumpSheet = true } label: {
                HStack(spacing: Spacing.xxs) {
                    Text(String(month.year))
                    Image(systemName: "chevron.down").font(.caption.weight(.bold))
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, Spacing.s)
                .frame(minHeight: 36)
                .glassEffect(.regular.interactive(), in: .capsule)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(String(month.year)), choose a month")
            Spacer()
            GlassEffectContainer(spacing: Spacing.xs) {
                HStack(spacing: Spacing.xs) {
                    roundButton("Previous month", systemImage: "chevron.left") { model.page(by: -1, reduceMotion: reduceMotion) }
                    roundButton("Next month", systemImage: "chevron.right") { model.page(by: 1, reduceMotion: reduceMotion) }
                    roundButton("Search", image: .folioSearch) { model.showsSearch = true }
                        .accessibilityIdentifier("calendar.search")
                    CalendarFilterMenu(model: model)
                        .foregroundStyle(.white)
                }
            }
        }
        .padding(Spacing.s)
    }

    private func roundButton(_ title: LocalizedStringKey, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(title, systemImage: systemImage, action: action)
            .labelStyle(.iconOnly)
            .font(.body.weight(.semibold))
            .foregroundStyle(.white)
            .frame(width: Spacing.minHitTarget, height: Spacing.minHitTarget)
            .glassEffect(.regular.interactive(), in: .circle)
    }

    private func roundButton(_ title: LocalizedStringKey, image: ImageResource, action: @escaping () -> Void) -> some View {
        Button(title, image: image, action: action)
            .labelStyle(.iconOnly)
            .font(.body.weight(.semibold))
            .foregroundStyle(.white)
            .frame(width: Spacing.minHitTarget, height: Spacing.minHitTarget)
            .glassEffect(.regular.interactive(), in: .circle)
    }

    private func countLine(_ counts: (pages: Int, days: Int)) -> String {
        guard counts.pages > 0 else { return String(localized: "Nothing kept yet. Tap a day to start.") }
        let pages = String(AttributedString(localized: "^[\(counts.pages) page](inflect: true)").characters)
        let days = String(AttributedString(localized: "^[\(counts.days) day](inflect: true) written").characters)
        return "\(pages) · \(days)"
    }
}

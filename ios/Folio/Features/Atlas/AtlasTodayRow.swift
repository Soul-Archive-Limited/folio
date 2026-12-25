import SwiftUI

/// "Today" under Atlas's month: a small calendar leaf, what's left, and a tap into the day.
struct AtlasTodayRow: View {
    let onOpen: () -> Void

    @Environment(DiaryStore.self) private var store

    var body: some View {
        let today = store.today
        let open = store.tasks(on: today).filter { !$0.isCompleted }.count
        let pages = store.entries(on: today).count
        Button(action: onOpen) {
            HStack(spacing: Spacing.s) {
                VStack(spacing: 0) {
                    Text(today.utcDate.formatted(Date.FormatStyle(timeZone: .gmt).weekday(.abbreviated)).uppercased())
                        .font(.system(size: 9, weight: .bold))
                        .tracking(1)
                    Text("\(today.day)").font(.title3.weight(.bold)).monospacedDigit()
                }
                .foregroundStyle(.atlasBase)
                .frame(width: 46, height: 46)
                .background(.ink, in: .rect(cornerRadius: 14))
                .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Today").folioFont(.headline).foregroundStyle(.ink)
                    Text(summary(open: open, pages: pages)).folioFont(.callout).foregroundStyle(.inkSecondary).lineLimit(2)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.subheadline.weight(.semibold)).foregroundStyle(.inkSecondary)
            }
            .padding(Spacing.s)
            .contentShape(.rect(cornerRadius: Radius.card))
        }
        .buttonStyle(.pressable)
        .folioGlass(in: .rect(cornerRadius: Radius.card), behindContent: true)
        .accessibilityIdentifier("atlas.today")
    }

    private func summary(open: Int, pages: Int) -> String {
        guard store.showsTodo else {
            return pages == 0 ? String(localized: "No pages yet")
                : String(AttributedString(localized: "^[\(pages) page](inflect: true)").characters)
        }
        let tasks = open == 0
            ? String(localized: "Nothing left to do")
            : String(AttributedString(localized: "^[\(open) to-do](inflect: true) left").characters)
        let written = pages == 0
            ? String(localized: "no page yet")
            : String(AttributedString(localized: "^[\(pages) page](inflect: true)").characters)
        return "\(tasks) · \(written)"
    }
}

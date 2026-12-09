import SwiftUI

/// The Tonight tab (Batch P, Daylight and Atlas): close the day in a few seconds — how it felt,
/// one line if you like, and what's still open. "Keep today" saves an ordinary page on today
/// (`TonightCheckIn`). No streaks and no reminders to come back: it's there when you want it.
struct TonightScreen: View {
    @Environment(DiaryStore.self) private var store
    @Environment(\.appDesign) private var design
    @AppStorage(TonightDayCount.key) private var dayCount: TonightDayCount = .year
    @Environment(\.newItemRequest) private var request
    @Environment(ToastCenter.self) private var toasts: ToastCenter?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var mood: Mood?
    @State private var line = ""
    @FocusState private var lineFocused: Bool

    var body: some View {
        let today = store.today
        // Both reads go through the store's revision, so a keep (a new page) redraws this.
        let kept = TonightCheckIn().keptEntry(on: today, store: store)
        let openTasks = store.tasks(on: today).filter { !$0.isCompleted }
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.l) {
                    header(today)
                    if let kept {
                        keptCard(kept)
                    } else {
                        checkIn(today)
                    }
                    if !openTasks.isEmpty {
                        TonightOpenTasks(tasks: openTasks, today: today)
                    }
                    TonightMonthStrip(today: today)
                }
                .padding(.horizontal, Spacing.sideMargin)
                .padding(.top, Spacing.s)
                .padding(.bottom, Spacing.xxxl)
            }
            .scrollDismissesKeyboard(.interactively)
            .readableWidth(760)
            .background { AuraBackground() }
            .toolbarVisibility(.hidden, for: .navigationBar)
        }
    }

    private func header(_ today: DayKey) -> some View {
        let date = today.utcDate.formatted(Date.FormatStyle(timeZone: .gmt).weekday(.wide).day().month(.wide))
        return VStack(alignment: .leading, spacing: Spacing.xxs) {
            if design == .atlas {
                // Atlas: "Day N" — of the year, or with Folio. Tap to choose (owner, Batch P).
                let number = TonightDayCount.number(dayCount, today: today, firstPage: store.profileStats().writingSince)
                Menu {
                    Picker("Count days", selection: $dayCount) {
                        ForEach(TonightDayCount.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                } label: {
                    HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                        Text("Day \(number)")
                            .font(.system(size: 40, weight: .bold))
                            .tracking(-1)
                            .foregroundStyle(.ink)
                        Image(systemName: "chevron.down")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.inkSecondary)
                    }
                }
                .accessibilityLabel("Day \(number) \(TonightDayCount.caption(dayCount, today: today))")
                .accessibilityHint("Choose what the day number counts")
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("tonight.dayCount")
                Text("\(TonightDayCount.caption(dayCount, today: today)) · \(date)")
                    .folioFont(.callout)
                    .foregroundStyle(.inkSecondary)
            } else {
                Text("Tonight")
                    .font(.system(size: 40, weight: .bold))
                    .tracking(-1)
                    .foregroundStyle(.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(date)
                    .folioFont(.callout)
                    .foregroundStyle(.inkSecondary)
            }
        }
        .padding(.top, Spacing.m)
    }

    private func checkIn(_ today: DayKey) -> some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            Text("How was today?")
                .folioFont(.title2)
                .foregroundStyle(.ink)
            TonightMoodPicker(mood: $mood)
            TextField("One line about today (optional)", text: $line, axis: .vertical)
                .lineLimit(1...4)
                .focused($lineFocused)
                .submitLabel(.done)
                .folioFont(.body)
                .padding(.horizontal, Spacing.m)
                .padding(.vertical, Spacing.s)
                .frame(minHeight: 52)
                .folioGlass(in: .rect(cornerRadius: 18))
                .accessibilityIdentifier("tonight.line")
            Button { keep(today) } label: {
                Text(mood.map { String(localized: "Keep today as \($0.title)") } ?? String(localized: "Pick how it felt"))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.glassProminent)
            .tint(.accentStrong)
            .disabled(mood == nil)
            .accessibilityIdentifier("tonight.keep")
            Text("It's saved as a page on today, like any other.")
                .font(.footnote)
                .foregroundStyle(.inkSecondary)
                .frame(maxWidth: .infinity)
        }
        .padding(Spacing.m)
        .folioGlass(in: .rect(cornerRadius: Radius.card))
    }

    private func keptCard(_ entry: Entry) -> some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            Label("Today is kept", systemImage: "checkmark.circle.fill")
                .folioFont(.headline)
                .foregroundStyle(.done)
            Button { request?.send(.openEntry(entry.id)) } label: {
                EntryCard(entry: entry, category: store.category(id: entry.categoryID), calendar: store.calendar)
            }
            .buttonStyle(.pressable)
            .accessibilityHint("Opens the page")
            Text("See you tomorrow. Add more to today any time with +.")
                .folioFont(.callout)
                .foregroundStyle(.inkSecondary)
        }
        .padding(Spacing.m)
        .folioGlass(in: .rect(cornerRadius: Radius.card))
        .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.97)))
    }

    private func keep(_ today: DayKey) {
        guard let mood else { return }
        lineFocused = false
        let parts = store.calendar.dateComponents([.hour, .minute], from: AppClock.now)
        let minutes = (parts.hour ?? 21) * 60 + (parts.minute ?? 0)
        do {
            try TonightCheckIn().keep(mood: mood, line: line, on: today, minutes: minutes, store: store)
            withAnimation(FolioMotion.confirm(reduceMotion: reduceMotion)) {
                line = ""
                self.mood = nil
            }
            toasts?.show(ToastMessage(text: "Today is kept", systemImage: "checkmark.circle"))
        } catch {
            toasts?.show(ToastMessage(text: "Couldn't save that. Please try again.", systemImage: "exclamationmark.triangle"))
        }
    }
}

#if DEBUG
#Preview("Daylight") {
    TonightScreen()
        .environment(PreviewData.previewStore())
        .environment(\.appDesign, .daylight)
}

#Preview("Atlas") {
    TonightScreen()
        .environment(PreviewData.previewStore())
        .environment(\.appDesign, .atlas)
        .preferredColorScheme(.dark)
}
#endif

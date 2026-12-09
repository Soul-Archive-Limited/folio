import SwiftUI

/// The inline "Add a to-do" row in Daylight's day panel. Understands "6pm", "tomorrow",
/// "on Friday"…; a line without a day goes on the selected day. Return adds and stays open
/// for the next one; the expand button opens the full task sheet (notes, reminder, repeat).
struct DaylightTaskField: View {
    let day: DayKey

    @Environment(DiaryStore.self) private var store
    @Environment(\.newItemRequest) private var request
    @Environment(ToastCenter.self) private var toasts: ToastCenter?
    @Environment(\.revealInScroll) private var reveal
    @State private var text = ""
    @FocusState private var focused: Bool

    static let revealID = "daylight.addTask.row"

    var body: some View {
        let preview = parsed
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            // A soft field and a dark square "+" (Batch P polish, from the approved preview).
            // With nothing typed, "+" opens the full task sheet (notes, reminder, repeat).
            HStack(spacing: Spacing.xs) {
                TextField("Add a to-do… try “Call Leo 6pm”", text: $text)
                    .focused($focused)
                    .submitLabel(.done)
                    .onSubmit(add)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.daylightInk)
                    .padding(.horizontal, 14)
                    .frame(minHeight: Spacing.minHitTarget)
                    .background(.daylightField, in: .rect(cornerRadius: 14, style: .continuous))
                    .accessibilityLabel("Add a to-do for this day")
                    .accessibilityIdentifier("daylight.addTask")
                    .onChange(of: focused) { _, isFocused in
                        guard isFocused, let reveal else { return }
                        // After the keyboard has risen, so "above the keyboard" is known.
                        Task { @MainActor in
                            try? await Task.sleep(for: .milliseconds(350))
                            reveal(Self.revealID)
                        }
                    }
                Button {
                    if text.trimmingCharacters(in: .whitespaces).isEmpty { request?.send(.task(day)) } else { add() }
                } label: {
                    Image(systemName: "plus")
                        .font(.body.weight(.bold))
                        .foregroundStyle(.daylightPage)
                        .frame(width: Spacing.minHitTarget, height: Spacing.minHitTarget)
                        .background(.daylightInk, in: .rect(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.pressable)
                .accessibilityLabel(text.isEmpty ? "New task with details" : "Add")
            }
            .frame(minHeight: Spacing.minHitTarget)
            if let preview, !text.trimmingCharacters(in: .whitespaces).isEmpty, preview.day != day || preview.minutesFromMidnight != nil {
                Text(chip(preview))
                    .font(.footnote)
                    .foregroundStyle(.accentText)
                    .padding(.leading, 14)
                    .transition(.opacity)
            }
        }
        .padding(.bottom, Spacing.xs)
        .id(Self.revealID)
    }

    private var parsed: QuickAddParser.Result? {
        guard !text.isEmpty else { return nil }
        let now = AppClock.now
        let parts = store.calendar.dateComponents([.hour, .minute], from: now)
        return DaylightQuickAdd.resolve(text, selected: day, today: store.today,
                                        minutesNow: (parts.hour ?? 0) * 60 + (parts.minute ?? 0),
                                        monthFirst: Locale.current.region == .unitedStates)
    }

    private func chip(_ result: QuickAddParser.Result) -> String {
        guard let target = result.day else { return "" }
        var words = target.utcDate.formatted(Date.FormatStyle(timeZone: .gmt).weekday(.abbreviated).day().month(.abbreviated))
        if let minutes = result.minutesFromMidnight {
            words += " · " + String(format: "%02d:%02d", minutes / 60, minutes % 60)
        }
        return words
    }

    private func add() {
        guard let result = parsed, !result.title.isEmpty else { return }
        do {
            try store.createTask(title: result.title, day: result.day, minutesFromMidnight: result.minutesFromMidnight)
            text = ""
            if let target = result.day, target != day {
                toasts?.show(ToastMessage(text: "Added to \(chip(result))", systemImage: "checklist"))
            }
        } catch {
            toasts?.show(ToastMessage(text: "Couldn't add that task.", systemImage: "exclamationmark.triangle"))
        }
    }
}

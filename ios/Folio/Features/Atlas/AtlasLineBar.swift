import SwiftUI

/// "One more line about this day…" at the foot of Atlas's day view (Batch P): a sentence
/// becomes a page on that day, with no sheet to open. For photos, mood or a place, the
/// "Add a page" card opens the full composer.
struct AtlasLineBar: View {
    let day: DayKey

    @Environment(DiaryStore.self) private var store
    @Environment(ToastCenter.self) private var toasts: ToastCenter?
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: Spacing.xs) {
            TextField("One more line about this day…", text: $text, axis: .vertical)
                .lineLimit(1...4)
                .focused($focused)
                .submitLabel(.send)
                .onSubmit(save)
                .foregroundStyle(.ink)
                .padding(.horizontal, Spacing.m)
                .padding(.vertical, Spacing.s)
                .frame(minHeight: 52)
                .glassEffect(.regular, in: .rect(cornerRadius: 26))
                .accessibilityIdentifier("atlas.line")
            Button(action: save) {
                Image(systemName: "arrow.up")
                    .font(.body.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 52, height: 52)
                    .background(trimmed.isEmpty ? AnyShapeStyle(.white.opacity(0.12)) : AnyShapeStyle(.accentStrong), in: .circle)
            }
            .buttonStyle(.pressable)
            .disabled(trimmed.isEmpty)
            .accessibilityLabel("Save line")
        }
    }

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    private func save() {
        guard !trimmed.isEmpty else { return }
        do {
            let minutes: Int? = day == store.today ? {
                let parts = store.calendar.dateComponents([.hour, .minute], from: AppClock.now)
                return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
            }() : nil
            try store.createEntry(body: trimmed, day: day, minutesFromMidnight: minutes)
            text = ""
            focused = false
            toasts?.show(ToastMessage(text: "Saved to \(day.utcDate.formatted(Date.FormatStyle(timeZone: .gmt).day().month(.wide)))",
                                      systemImage: "checkmark.circle"))
        } catch {
            toasts?.show(ToastMessage(text: "Couldn't save that. Please try again.", systemImage: "exclamationmark.triangle"))
        }
    }
}

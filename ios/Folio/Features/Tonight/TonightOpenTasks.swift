import SwiftUI

/// Today's unfinished tasks at night: tick them, or move them to tomorrow in one tap.
struct TonightOpenTasks: View {
    let tasks: [TaskItem]
    let today: DayKey

    @Environment(DiaryStore.self) private var store
    @Environment(ToastCenter.self) private var toasts: ToastCenter?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack {
                PanelSectionTitle(title: "Still open today")
                Spacer()
                if tasks.count > 1 {
                    Button("Move all to tomorrow") { move(tasks) }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.accentText)
                        .frame(minHeight: Spacing.minHitTarget)
                }
            }
            VStack(spacing: 0) {
                ForEach(tasks) { task in
                    HStack(spacing: Spacing.xs) {
                        DayTaskRow(task: task, tint: store.category(id: task.categoryID)?.color.color ?? .ink) {
                            store.setCompleted(task, !task.isCompleted)
                        }
                        Button { move([task]) } label: {
                            Image(systemName: "arrow.turn.down.right")
                                .font(.subheadline.weight(.semibold))
                                .frame(width: Spacing.minHitTarget, height: Spacing.minHitTarget)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.pressable)
                        .foregroundStyle(.inkSecondary)
                        .accessibilityLabel("Move \(task.title) to tomorrow")
                    }
                    .frame(minHeight: Spacing.minHitTarget)
                }
            }
        }
        // The title sits inside the card, so it reads over Tonight's photo (Batch P polish).
        .padding(.horizontal, Spacing.s)
        .padding(.vertical, Spacing.xs)
        .folioGlass(in: .rect(cornerRadius: Radius.card))
    }

    private func move(_ items: [TaskItem]) {
        let tomorrow = today.adding(days: 1)
        for task in items { store.reschedule(task, to: tomorrow, minutesFromMidnight: task.minutesFromMidnight) }
        let text: LocalizedStringResource = items.count == 1 ? "Moved to tomorrow" : "Moved \(items.count) tasks to tomorrow"
        toasts?.show(ToastMessage(text: text, systemImage: "arrow.turn.down.right"))
    }
}

import SwiftUI

/// A to-do in Daylight's day sheet: the round tick, the title, and its time as an accent pill
/// (grey once done) (Batch P polish, from the approved preview). Same actions as `DayTaskRow`.
struct DaylightTaskRow: View {
    let task: TaskItem
    let onToggle: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: Spacing.s) {
            TaskCheckbox(isOn: task.isCompleted, tint: .accent, action: onToggle)
            VStack(alignment: .leading, spacing: 1) {
                Text(task.title)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(task.isCompleted ? AnyShapeStyle(.daylightMuted) : AnyShapeStyle(.daylightInk))
                    .strikethrough(task.isCompleted, color: .daylightMuted)
                    .lineLimit(1)
                if let notes = task.notes, !notes.isEmpty {
                    Text(notes).font(.caption).foregroundStyle(.daylightLabel).lineLimit(1)
                }
            }
            Spacer(minLength: 0)
            if let minutes = task.minutesFromMidnight {
                Text(String(format: "%02d:%02d", minutes / 60, minutes % 60))
                    .font(.caption.weight(.bold).monospacedDigit())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .frame(height: 26)
                    .background(task.isCompleted ? AnyShapeStyle(.daylightMuted) : AnyShapeStyle(.accentStrong), in: .capsule)
            }
        }
        .frame(minHeight: 48)
        .overlay(alignment: .bottom) { Rectangle().fill(.daylightLine).frame(height: 1) }
        .animation(FolioMotion.standard(reduceMotion: reduceMotion), value: task.isCompleted)
        .accessibilityElement(children: .combine)
        .accessibilityValue(task.isCompleted ? "Done" : "Not done")
        .accessibilityAction(named: task.isCompleted ? "Mark as not done" : "Mark as done", onToggle)
        .accessibilityIdentifier("day-task-row")
    }
}

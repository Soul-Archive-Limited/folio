import SwiftUI

/// An empty Journal section in Daylight: a dashed button that opens the composer on this day
/// (Batch P polish, from the approved preview).
struct DaylightWriteButton: View {
    let day: DayKey
    let isToday: Bool

    @Environment(\.newItemRequest) private var request

    var body: some View {
        Button { request?.send(.entry(day)) } label: {
            Label(isToday ? "Write tonight’s page" : "Write a page for this day", systemImage: "pencil")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.accentText)
                .frame(maxWidth: .infinity, minHeight: 62)
                .background {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(.daylightRing, style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
                }
                .contentShape(.rect(cornerRadius: 18))
        }
        .buttonStyle(.pressable)
        .accessibilityIdentifier("daylight.write")
    }
}

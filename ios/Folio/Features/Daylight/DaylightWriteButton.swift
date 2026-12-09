import SwiftUI

/// An empty Journal section in Daylight: a dashed card that opens the composer on this day.
struct DaylightWriteButton: View {
    let day: DayKey
    let isToday: Bool

    @Environment(\.newItemRequest) private var request

    var body: some View {
        Button { request?.send(.entry(day)) } label: {
            HStack(spacing: Spacing.s) {
                Image(.folioPageNew)
                    .font(.title3)
                    .foregroundStyle(.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text(isToday ? "Write today's page" : "Write a page for this day")
                        .folioFont(.headline)
                        .foregroundStyle(.ink)
                    Text(isToday ? "What happened today?" : "What do you remember about this day?")
                        .folioFont(.callout)
                        .foregroundStyle(.inkSecondary)
                }
                Spacer(minLength: 0)
            }
            .padding(Spacing.m)
            .frame(maxWidth: .infinity, minHeight: 64)
            .background {
                RoundedRectangle(cornerRadius: Radius.card)
                    .strokeBorder(.inkTertiary, style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
            }
            .contentShape(.rect(cornerRadius: Radius.card))
        }
        .buttonStyle(.pressable)
        .accessibilityIdentifier("daylight.write")
    }
}

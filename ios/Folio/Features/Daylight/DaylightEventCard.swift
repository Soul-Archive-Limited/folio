import SwiftUI

/// An Apple Calendar event in Daylight's day sheet: a warm card with the calendar's colour as
/// a bar, the title, "Apple Calendar" and the time (Batch P polish, from the approved preview).
struct DaylightEventCard: View {
    let event: CalendarEvents.Event
    let day: DayKey
    let calendar: Calendar

    var body: some View {
        HStack(spacing: Spacing.s) {
            Capsule().fill(event.color).frame(width: 4, height: 30)
            VStack(alignment: .leading, spacing: 1) {
                Text(event.title).font(.subheadline.weight(.bold)).foregroundStyle(.daylightInk).lineLimit(1)
                Text("Apple Calendar").font(.caption).foregroundStyle(.daylightLabel)
            }
            Spacer(minLength: 0)
            Text(DayEventsSection.time(event, day: day, calendar: calendar))
                .font(.footnote.weight(.semibold).monospacedDigit())
                .foregroundStyle(.daylightLabel)
        }
        .padding(.horizontal, Spacing.s)
        .padding(.vertical, 10)
        .background(.daylightEventCard, in: .rect(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

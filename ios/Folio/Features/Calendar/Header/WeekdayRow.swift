import SwiftUI

/// Weekday initials in `caption` / `inkSecondary` (AA contrast; DECISIONS 211), starting on the chosen first weekday.
struct WeekdayRow: View {
    let firstWeekday: Int
    let layout: CalendarLayout
    @State private var showsKey = false
    @Environment(\.appDesign) private var design

    var body: some View {
        HStack(spacing: CalendarLayout.gap) {
            ForEach(0..<7, id: \.self) { offset in
                let weekday = (firstWeekday - 1 + offset) % 7
                // Daylight: one quiet letter per day, as in its approved preview (Batch P polish).
                Text(design == .daylight ? Self.letters[weekday] : Self.symbols[weekday])
                    .modifier(WeekdayStyle(isDaylight: design == .daylight))
                    .frame(width: layout.cellSize)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, CalendarLayout.panelPadding)
        .frame(maxWidth: .infinity)
        // Long-press the weekdays for the key to the marks (Batch I).
        .contentShape(.rect)
        .onLongPressGesture(minimumDuration: 0.4) { showsKey = true }
        // VoiceOver: each day cell speaks its weekday; the marks key is an action on the month title.
        .accessibilityHidden(true)
        .sheet(isPresented: $showsKey) { MarkersKeyView() }
        .folioHaptic(.selection, trigger: showsKey)
    }

    static var letters: [String] {
        let symbols = Calendar.current.veryShortStandaloneWeekdaySymbols
        return symbols.count == 7 ? symbols : ["S", "M", "T", "W", "T", "F", "S"]
    }

    static var symbols: [String] {
        Calendar.current.veryShortStandaloneWeekdaySymbols.count == 7
            ? Calendar.current.shortStandaloneWeekdaySymbols.map { String($0.prefix(3)) }
            : ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    }
}

private struct WeekdayStyle: ViewModifier {
    let isDaylight: Bool

    func body(content: Content) -> some View {
        if isDaylight {
            content.font(.caption.weight(.semibold)).foregroundStyle(.daylightInk.opacity(0.55))
        } else {
            content.folioFont(.caption).foregroundStyle(.inkSecondary)
        }
    }
}

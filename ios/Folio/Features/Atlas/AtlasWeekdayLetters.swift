import SwiftUI

/// M T W T F S S, in the week's order for this person.
struct AtlasWeekdayLetters: View {
    let firstWeekday: Int

    var body: some View {
        let symbols = Calendar.current.veryShortStandaloneWeekdaySymbols
        HStack(spacing: AtlasMonthGrid.gap) {
            ForEach(0..<7, id: \.self) { index in
                Text(symbols[(firstWeekday - 1 + index) % 7])
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.inkTertiary)
                    .frame(maxWidth: .infinity)
            }
        }
        .accessibilityHidden(true)
    }
}

import SwiftUI

/// A month's whole name, as big as fits on one line — "September" shrinks to fit rather than
/// being cut (owner, round 2). Light from the top, like print on a photo.
struct AtlasMonthName: View {
    let month: MonthKey
    var size: Double = 86

    var body: some View {
        Text(month.firstDay.utcDate.formatted(Date.FormatStyle(timeZone: .gmt).month(.wide)))
            .font(.system(size: size, weight: .bold))
            .tracking(-size * 0.04)
            .lineLimit(1)
            .minimumScaleFactor(0.3)
            .foregroundStyle(
                LinearGradient(colors: [.white, .white.opacity(0.9), .white.opacity(0.6)], startPoint: .top, endPoint: .bottom)
            )
            .shadow(color: .black.opacity(0.25), radius: 12, y: 4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

import SwiftUI

/// What the "+" circle beside Daylight's and Atlas's tab bar opens (Batch P polish, from the
/// approved preview): "Add to Tuesday 8 December" and the four ways to add — a page, a to-do,
/// a dictated page or a scanned paper page. Classic keeps its long-press menu on the "+".
struct AddChooserSheet: View {
    let day: DayKey
    let onChoose: (NewItemRequest) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("Add to \(day.utcDate.formatted(Date.FormatStyle(timeZone: .gmt).weekday(.wide).day().month(.wide)))")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.inkSecondary)
                .padding(.bottom, Spacing.xxs)
            option("A page", detail: "Words, photos, a mood and a place", image: Image(.folioPageNew), tint: .accent, request: .entry(day))
            option("A to-do", detail: "Try “Call Mum tomorrow 6pm”", image: Image(.folioTaskAdd), tint: .done, request: .task(day))
            option("Speak a page", detail: "Dictate it; Folio types it out", image: Image(.folioDictate), tint: .daylightEvent, request: .dictation(day))
            option("Scan a paper page", detail: "From a notebook or a letter", image: Image(.folioScan), tint: .inkSecondary, request: .scan)
        }
        .padding(.horizontal, Spacing.m)
        .padding(.top, Spacing.l)
        .presentationDetents([.height(372)])
        .presentationDragIndicator(.visible)
        .accessibilityIdentifier("add.chooser")
    }

    private func option(_ title: LocalizedStringKey, detail: LocalizedStringKey, image: Image, tint: Color,
                        request: NewItemRequest) -> some View {
        Button {
            onChoose(request)
            dismiss()
        } label: {
            HStack(spacing: Spacing.s) {
                image
                    .font(.title3)
                    .foregroundStyle(tint)
                    .frame(width: 40, height: 40)
                    .background(tint.opacity(0.14), in: .rect(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).font(.body.weight(.bold)).foregroundStyle(.ink)
                    Text(detail).font(.caption).foregroundStyle(.inkSecondary)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 64)
            .background(.ink.opacity(0.05), in: .rect(cornerRadius: 18, style: .continuous))
            .contentShape(.rect(cornerRadius: 18))
        }
        .buttonStyle(.pressable)
    }
}

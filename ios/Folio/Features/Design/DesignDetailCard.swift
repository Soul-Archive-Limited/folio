import SwiftUI

/// What the chosen design is for, under the row of phones (Batch P): its name, one line,
/// who will like it and what it brings, each point with its symbol.
struct DesignDetailCard: View {
    let design: AppDesign

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            HStack(spacing: Spacing.s) {
                Image(systemName: design.symbol)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(.accentStrong, in: .rect(cornerRadius: 11))
                VStack(alignment: .leading, spacing: 1) {
                    Text(design.title).folioFont(.title2).foregroundStyle(.ink)
                    Text("In use on this iPhone").font(.footnote).foregroundStyle(.inkSecondary)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            Text(design.tagline).folioFont(.headline).foregroundStyle(.ink)
            Text(design.goodFor).folioFont(.callout).foregroundStyle(.inkSecondary)
            Divider().padding(.vertical, Spacing.xxs)
            VStack(alignment: .leading, spacing: Spacing.s) {
                ForEach(Array(design.features.enumerated()), id: \.offset) { _, feature in
                    Label {
                        Text(feature.text).folioFont(.callout).foregroundStyle(.ink)
                    } icon: {
                        Image(systemName: feature.symbol)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.accent)
                            .frame(width: 28, height: 28)
                            .background(.accent.opacity(0.12), in: .rect(cornerRadius: 8))
                    }
                    .labelStyle(.titleAndIcon)
                }
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.m)
        .folioGlass(in: .rect(cornerRadius: Radius.card))
        .accessibilityIdentifier("design.detail")
    }
}

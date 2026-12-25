import SwiftUI

/// The layout every Profile page shares: each `Section` in one glass panel with inset hairlines
/// between its rows, exactly like the groups on the Profile root.
struct ProfileList<Content: View>: View {
    @ViewBuilder let content: Content

    @Environment(\.closeProfile) private var closeProfile

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.l) {
                ForEach(sections: content) { section in
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        if !section.header.isEmpty {
                            section.header
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.inkSecondary)
                                .padding(.horizontal, Spacing.s)
                                .accessibilityAddTraits(.isHeader)
                        }
                        if !section.content.isEmpty { panel(section.content) }
                        if !section.footer.isEmpty {
                            section.footer
                                .font(.footnote)
                                .foregroundStyle(.inkSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.horizontal, Spacing.s)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, closeProfile == nil ? Spacing.m : Spacing.sideMargin)
            .padding(.top, Spacing.s)
            .padding(.bottom, Spacing.xxl)
        }
        .tint(.accentStrong)
        .background { AuraBackground() }
        .readableWidth()
    }

    private func panel(_ rows: SubviewsCollection) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(rows) { row in
                row
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Spacing.s)
                if row.id != rows.last?.id {
                    Rectangle().fill(.hairline).frame(height: 1).padding(.leading, Spacing.s + 26 + Spacing.s)
                }
            }
        }
        .clipShape(.rect(cornerRadius: Radius.card))
        .folioGlass(in: .rect(cornerRadius: Radius.card), behindContent: true)
    }
}

/// A setting with a few choices: the whole row opens a menu, and the chosen value shows at the end.
struct ProfileMenuRow<Value: Hashable, Options: View>: View {
    let label: ProfileRowLabel
    @Binding var selection: Value
    @ViewBuilder let options: Options

    var body: some View {
        Menu {
            Picker(selection: $selection) { options } label: { EmptyView() }
                .pickerStyle(.inline)
        } label: {
            label
        }
        .buttonStyle(.plain)
    }
}

import SwiftUI

/// Folio's iPhone tab bar (owner's reference, December 2026): one glass pill of tabs, where the
/// chosen tab shows its icon and name and the others only their icons, and "+" beside it as a
/// circle filled with the theme colour. Same in every design; iPad keeps the system sidebar.
struct FolioTabBar: View {
    let tabs: [AppTab]
    @Binding var selection: AppTab
    let onAdd: () -> Void

    @Environment(TabBarLayout.self) private var layout
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Namespace private var pill

    static let height: Double = 62
    static let addDiameter: Double = 62

    /// Space below the bar: it dips into the home indicator's area as the system bar does, and
    /// keeps a small margin on iPhones without one.
    static func bottomGap(safeBottom: Double) -> Double {
        safeBottom > 0 ? max(safeBottom - 13, Spacing.s) : Spacing.m
    }

    var body: some View {
        GlassEffectContainer(spacing: Spacing.s) {
            HStack(spacing: Spacing.s) {
                HStack(spacing: 0) {
                    ForEach(tabs, id: \.self) { tab in
                        item(tab)
                    }
                }
                .padding(5)
                .frame(height: Self.height)
                .glassEffect(.regular.interactive(), in: .capsule)
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { layout.platter = $0 }
                .accessibilityElement(children: .contain)
                .accessibilityAddTraits(.isTabBar)
                .accessibilityIdentifier("tabBar")

                Button(action: onAdd) {
                    Image(systemName: "plus")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(width: Self.addDiameter, height: Self.addDiameter)
                        .contentShape(.circle)
                }
                .buttonStyle(.plain)
                .glassEffect(.regular.tint(.accentStrong).interactive(), in: .circle)
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { layout.add = $0 }
                .accessibilityLabel("New page")
                .accessibilityHint("Opens a page to write, dictate or scan")
                .accessibilityInputLabels(["New page", "Add", "Plus", "New entry"])
                .accessibilityIdentifier("tab.add")
            }
        }
        .padding(.horizontal, Spacing.sideMargin)
    }

    private func item(_ tab: AppTab) -> some View {
        let selected = selection == tab
        // At accessibility text sizes the name would crowd the bar: icons only, with the Large
        // Content Viewer on a long press.
        let showsName = selected && !dynamicTypeSize.isAccessibilitySize
        return Button {
            guard selection != tab else { return }
            withAnimation(reduceMotion ? FolioMotion.reduced : .spring(duration: 0.38, bounce: 0.18)) { selection = tab }
        } label: {
            HStack(spacing: 6) {
                tab.icon
                    .font(.system(size: 20, weight: selected ? .semibold : .regular))
                if showsName {
                    Text(tab.title)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .fixedSize()
                        .transition(.opacity.combined(with: .scale(scale: 0.8, anchor: .leading)))
                }
            }
            .foregroundStyle(selected ? AnyShapeStyle(.accentText) : AnyShapeStyle(.ink.opacity(0.75)))
            .padding(.horizontal, showsName ? Spacing.m : 0)
            .frame(maxWidth: showsName ? nil : .infinity, minHeight: Self.height - 10)
            .background {
                if selected {
                    Capsule().fill(Color.accent.opacity(0.16))
                        .matchedGeometryEffect(id: "selected", in: pill)
                }
            }
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { layout.items[tab] = $0 }
        .accessibilityLabel(Text(tab.title))
        .accessibilityAddTraits(selected ? [.isSelected] : [])
        .accessibilityShowsLargeContentViewer { tab.icon; Text(tab.title) }
        .accessibilityIdentifier("tab.\(tab)")
    }
}

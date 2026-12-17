import SwiftUI

/// Draws the design guide over the whole app (Batch P polish): the screen dims, the stop's
/// control stays lit with a soft ring, and the card sits above or below it. The dim takes every
/// touch, so the guide is the one thing to do until it's done or skipped.
struct DesignGuideOverlay: View {
    let guide: DesignGuideModel

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var cardHeight: Double = 200
    @State private var platter: CGRect?
    @State private var addCircle: CGRect?
    /// iPhone: Folio's own tab bar reports its parts directly.
    @Environment(TabBarLayout.self) private var barLayout: TabBarLayout?

    private static let inset: Double = 8

    var body: some View {
        GeometryReader { proxy in
            if let step = guide.current, let design = guide.design {
                let hole = target(step, design: design, in: proxy).insetBy(dx: -Self.inset, dy: -Self.inset)
                let radius = cornerRadius(step, hole)
                ZStack(alignment: .topLeading) {
                    Color.black.opacity(0.55)
                        .mask {
                            Rectangle()
                                .overlay(alignment: .topLeading) {
                                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                                        .frame(width: hole.width, height: hole.height)
                                        .offset(x: hole.minX, y: hole.minY)
                                        .blendMode(.destinationOut)
                                }
                                .compositingGroup()
                        }
                        .contentShape(.rect)
                        .onTapGesture {}
                        .accessibilityHidden(true)
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(.white.opacity(0.9), lineWidth: 2)
                        .shadow(color: .accent.opacity(0.6), radius: 10)
                        .frame(width: hole.width, height: hole.height)
                        .offset(x: hole.minX, y: hole.minY)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                    DesignGuideCard(guide: guide, step: step, design: design)
                        .id(step)
                        .onGeometryChange(for: Double.self) { $0.size.height } action: { cardHeight = $0 }
                        .padding(.horizontal, Spacing.m)
                        .frame(width: proxy.size.width)
                        .offset(y: cardY(around: hole, in: proxy.size))
                        .transition(.opacity)
                }
                .transition(.opacity)
            }
        }
        .ignoresSafeArea()
        .background {
            TabBarPlatterReader { platter = $0; addCircle = $1 }
                .allowsHitTesting(false).accessibilityHidden(true)
        }
        .animation(reduceMotion ? FolioMotion.reduced : .smooth(duration: 0.35), value: guide.current)
    }

    /// Where the stop's control is, in this overlay's space. Tab-bar stops are read from the
    /// bar itself; the day's panel is cut to what's on screen above the bar.
    private func target(_ step: DesignGuideStep, design: AppDesign, in proxy: GeometryProxy) -> CGRect {
        let origin = proxy.frame(in: .global).origin
        let bar = barLayout?.platter ?? platter ?? CGRect(x: 21, y: proxy.size.height - 96, width: proxy.size.width - 100, height: 62)
        let frame: CGRect
        switch step {
        case .add:
            frame = barLayout?.add ?? addCircle ?? CGRect(x: bar.maxX + 8, y: bar.minY, width: bar.height, height: bar.height)
        case .tonight where barLayout?.items[.tonight] != nil:
            frame = barLayout?.items[.tonight] ?? .zero
        case .tonight:
            let pad = 4.0
            let slot = (bar.width - pad * 2) / Double(max(design.tabs.count, 1))
            let index = Double(design.tabs.firstIndex(of: .tonight) ?? 3)
            frame = CGRect(x: bar.minX + pad + slot * index, y: bar.minY + pad, width: slot, height: bar.height - pad * 2)
        case .day:
            let panel = guide.anchors[step] ?? .zero
            let bottom = bar.minY - Spacing.m
            frame = CGRect(x: panel.minX, y: panel.minY, width: panel.width, height: max(0, min(panel.maxY, bottom) - panel.minY))
        default:
            frame = guide.anchors[step] ?? .zero
        }
        return frame.offsetBy(dx: -origin.x, dy: -origin.y)
    }

    private func cornerRadius(_ step: DesignGuideStep, _ hole: CGRect) -> Double {
        switch step {
        case .month, .cover, .day: Radius.card + Self.inset
        default: min(hole.width, hole.height) / 2
        }
    }

    /// Below the control when there's room, else above it.
    private func cardY(around hole: CGRect, in size: CGSize) -> Double {
        let gap = Spacing.m
        let top = 64.0
        if hole.maxY + gap + cardHeight <= size.height - 40 { return hole.maxY + gap }
        return max(hole.minY - gap - cardHeight, top)
    }
}

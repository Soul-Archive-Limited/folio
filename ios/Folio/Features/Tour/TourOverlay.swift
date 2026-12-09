import SwiftUI
import UIKit

extension View {
    /// Reports this view's frame as the anchor for a tour step, measured in its host's own
    /// coordinate space. (The composer is a sheet that moves and scales while it presents, so
    /// screen coordinates put step 4's ring off its tool row — owner's test, Batch I.)
    func tourAnchor(_ step: TourStep, _ tour: TourModel?) -> some View {
        let host = step.host
        return onGeometryChange(for: CGRect.self) { $0.frame(in: host.coordinateSpace) } action: { frame in
            tour?.anchors[step] = frame
        }
    }

    /// Draws the current tour card when it belongs to this surface: the main tab view, or the
    /// composer sheet (a sheet is its own presentation, so it needs its own host).
    func tourHost(_ host: TourStep.Host, _ tour: TourModel?) -> some View {
        coordinateSpace(host.coordinateSpace)
            .overlay {
                if let tour { TourOverlay(host: host, tour: tour) }
            }
    }
}

/// Places the card next to its anchor (below when there's room, else above) and rings the
/// anchor so it's clear what the step is about. Only the card takes touches.
private struct TourOverlay: View {
    let host: TourStep.Host
    let tour: TourModel

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.appDesign) private var design
    @State private var cardHeight: Double = 190
    /// The tab bar's glass platter in window coordinates, read from the bar itself.
    @State private var tabPlatter: CGRect?
    /// Daylight and Atlas: the "+" circle beside the platter, in window coordinates.
    @State private var addCircle: CGRect?

    /// Even space between a target and its ring; the ring's corners stay concentric.
    private static let ringInset: Double = 6

    var body: some View {
        GeometryReader { proxy in
            if let step = tour.visible, step.host == host {
                let target = anchor(for: step, in: proxy)
                let ring = target.insetBy(dx: -Self.ringInset, dy: -Self.ringInset)
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: highlightRadius(step, target) + Self.ringInset, style: .continuous)
                        .strokeBorder(.accent, lineWidth: 2.5)
                        .shadow(color: .accent.opacity(0.45), radius: 8)
                        .frame(width: ring.width, height: ring.height)
                        .offset(x: ring.minX, y: ring.minY)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                    TourCard(step: step, tour: tour)
                        .onGeometryChange(for: Double.self) { $0.size.height } action: { cardHeight = $0 }
                        .padding(.horizontal, Spacing.m)
                        .frame(width: proxy.size.width)
                        .offset(y: cardY(below: target, in: proxy.size))
                }
                .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.96)))
                .id(step)
            }
        }
        .background {
            if host == .main {
                TabBarPlatterReader { platter, circle in
                    tabPlatter = platter
                    addCircle = circle
                    // The "+" step waits for an anchor; in Daylight and Atlas it's this circle.
                    if design.hasAddTab, let circle { tour.anchors[.add] = circle }
                }
                .allowsHitTesting(false).accessibilityHidden(true)
            }
        }
        .animation(reduceMotion ? FolioMotion.reduced : .smooth(duration: 0.3), value: tour.visible)
    }

    private func anchor(for step: TourStep, in proxy: GeometryProxy) -> CGRect {
        switch step {
        // The tab bar has four tabs in Classic and five with Tonight (Batch P).
        case .todo: return tabItem(design.tabs.firstIndex(of: .todo) ?? 2, in: proxy)
        case .profile where design.tabs.contains(.profile):
            return tabItem(design.tabs.firstIndex(of: .profile) ?? 3, in: proxy)
        case .add where design.hasAddTab && addCircle != nil:
            let origin = proxy.frame(in: .global).origin
            return (addCircle ?? .zero).offsetBy(dx: -origin.x, dy: -origin.y)
        default:
            let origin = proxy.frame(in: host.coordinateSpace).origin
            let frame = tour.anchors[step] ?? .zero
            return frame.offsetBy(dx: -origin.x, dy: -origin.y)
        }
    }

    /// The system tab bar can't anchor anything itself: its items are measured from the bar's
    /// live glass platter (equal slots, the selection pill's inset), on every screen size.
    private func tabItem(_ index: Int, in proxy: GeometryProxy) -> CGRect {
        let origin = proxy.frame(in: .global).origin
        let platter = (tabPlatter ?? CGRect(x: 21, y: proxy.size.height - 62, width: proxy.size.width - 42, height: 62))
            .offsetBy(dx: -origin.x, dy: -origin.y)
        let pad = 4.0
        let slot = (platter.width - pad * 2) / Double(design.tabs.count)
        return CGRect(x: platter.minX + pad + slot * Double(index), y: platter.minY + pad,
                      width: slot, height: platter.height - pad * 2)
    }

    /// The target's own corner radius; the ring adds its inset to stay concentric.
    private func highlightRadius(_ step: TourStep, _ target: CGRect) -> Double {
        switch step {
        case .month: Radius.card
        case .tapDay: Radius.dayCell
        default: min(target.width, target.height) / 2
        }
    }

    private func cardY(below target: CGRect, in size: CGSize) -> Double {
        let gap = Spacing.m
        if target.maxY + gap + cardHeight <= size.height - Spacing.s { return target.maxY + gap }
        return max(target.minY - gap - cardHeight, Spacing.s)
    }
}

nonisolated extension TourStep.Host {
    var coordinateSpace: NamedCoordinateSpace {
        switch self {
        case .main: .named("tour.main")
        case .composer: .named("tour.composer")
        }
    }
}

/// Finds the window's tab bar and reports its visible glass platter (window coordinates).
private struct TabBarPlatterReader: UIViewRepresentable {
    /// The platter, and the separate "+" circle when there is one.
    var onChange: (CGRect?, CGRect?) -> Void

    func makeUIView(context: Context) -> ReaderView { ReaderView() }

    func updateUIView(_ view: ReaderView, context: Context) {
        view.onChange = onChange
        view.setNeedsLayout()
    }

    final class ReaderView: UIView {
        var onChange: ((CGRect?, CGRect?) -> Void)?
        private var last: [CGRect?] = []

        override func didMoveToWindow() {
            super.didMoveToWindow()
            report()
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            // The tab bar lays out after this overlay on first appearance.
            DispatchQueue.main.async { [weak self] in self?.report() }
        }

        private func report() {
            guard let window, let bar = Self.tabBar(in: window) else { return }
            let visible = bar.subviews
                .filter { !$0.isHidden && $0.alpha > 0.01 && $0.bounds.width >= 40 && $0.frame.height <= bar.bounds.height }
            let platter = visible.max { $0.bounds.width < $1.bounds.width }
            // The search-role tab ("+") is a roughly round platter of its own to the right.
            let circle = visible
                .filter { $0 !== platter && $0.bounds.width <= $0.bounds.height * 1.3 && $0.frame.minX > (platter?.frame.maxX ?? 0) }
                .max { $0.frame.maxX < $1.frame.maxX }
            let frames = [platter, circle].map { $0.map { bar.convert($0.frame, to: nil) } }
            guard frames != last else { return }
            last = frames
            onChange?(frames[0], frames[1])
        }

        private static func tabBar(in view: UIView) -> UITabBar? {
            if let bar = view as? UITabBar, !bar.isHidden { return bar }
            for sub in view.subviews { if let bar = tabBar(in: sub) { return bar } }
            return nil
        }
    }
}

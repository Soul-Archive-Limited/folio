import SwiftUI
import UIKit

/// Finds the window's tab bar and reports its visible glass platter (window coordinates).
struct TabBarPlatterReader: UIViewRepresentable {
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

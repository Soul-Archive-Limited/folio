import SwiftUI
import UIKit

/// iPhone: keeps the system tab bar in place but invisible under Folio's own bar (December 2026).
/// The system bar still sets every tab's bottom safe area — pushed screens and the keyboard
/// included — so nothing has to measure the new bar; it just no longer draws or takes touches.
struct SystemTabBarConcealer: UIViewRepresentable {
    var isConcealed: Bool

    func makeUIView(context: Context) -> ConcealerView { ConcealerView() }

    func updateUIView(_ view: ConcealerView, context: Context) {
        view.isConcealed = isConcealed
        view.apply()
    }

    final class ConcealerView: UIView {
        var isConcealed = true
        private weak var bar: UITabBar?
        private var watch: NSKeyValueObservation?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            DispatchQueue.main.async { [weak self] in self?.apply() }
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            DispatchQueue.main.async { [weak self] in self?.apply() }
        }

        func apply() {
            guard let window else { return }
            if bar == nil, let found = Self.tabBar(in: window) {
                bar = found
                // UIKit animates the bar's alpha in some transitions; keep it at zero.
                watch = found.observe(\.alpha, options: [.new]) { [weak self] bar, _ in
                    MainActor.assumeIsolated {
                        guard let self, self.isConcealed, bar.alpha != 0 else { return }
                        bar.alpha = 0
                    }
                }
            }
            guard let bar else { return }
            bar.alpha = isConcealed ? 0 : 1
            bar.isUserInteractionEnabled = !isConcealed
            bar.accessibilityElementsHidden = isConcealed
        }

        private static func tabBar(in view: UIView) -> UITabBar? {
            if let bar = view as? UITabBar { return bar }
            for sub in view.subviews { if let bar = tabBar(in: sub) { return bar } }
            return nil
        }
    }
}
